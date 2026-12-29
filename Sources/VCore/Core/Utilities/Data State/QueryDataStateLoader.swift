//
//  QueryDataStateLoader.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/9/26.
//

import Foundation
public import Observation

/// Loader that holds a `DataState` whose value is fetched for some external parameter, such as a selected day,
/// and re-fetches when a `View` drives it again after that parameter changes.
///
/// A synchronous `cached` peek resolves a warm value in the caller's cycle, so switching to already-fetched
/// data never flashes `loading`. A miss loads asynchronously and shows `loading`.
///
/// Loads are latest-wins. Every `fetch` supersedes the previous one, so rapidly changing the parameter can
/// neither resolve a stale value onto the current parameter nor drop the newest request.
///
/// A revalidation, such as a refetch after a mutation, keeps the current value visible on a cache miss
/// and sets `isRevalidating` until the new value arrives, so the `View` never collapses to `loading`.
///
/// Load that shows `loading` is reported to `DataStateLoadTracker`, with the caller's `fileID` and `function`.
///
///     @State private var projectLoader: QueryDataStateLoader<Project> = .init()
///
///     var body: some View {
///         contentView
///             .autoLoad(projectLoader.state, perform: fetchProject)
///             .onChange(of: projectID) { fetchProject() }
///     }
///
///     private func fetchProject() {
///         projectLoader.fetch(
///             cached: { projectRepository.cachedProject(id: projectID) },
///             operation: { try await projectRepository.fetchProject(id: projectID) },
///             onError: { onError($0) }
///         )
///     }
///
@Observable
public final class QueryDataStateLoader<Value> {
    // MARK: Properties
    /// State.
    public private(set) var state: DataState<Value, any Error> = .idle

    /// Indicates if a revalidation is in flight, while the current value stays visible.
    public private(set) var isRevalidating: Bool = false

    @ObservationIgnored private var task: Task<Void, Never>?

    // Latest-wins, so only the newest load may write `state`. A superseded load that completes late is dropped,
    // so rapidly switching keys can neither resolve a stale value onto the current key nor lose the newest request.
    @ObservationIgnored private var activeToken: UInt64 = 0

    @ObservationIgnored private var activeLoad: DataStateLoad? // The active token's, while it shows `loading`

    // MARK: Initializers
    /// Initializes `QueryDataStateLoader`.
    public init() {}

    // MARK: Operations
    /// Drives `state` from `operation`, cache-first.
    ///
    /// Call it from `View` when the parameter changes.
    ///
    /// `cached` is a synchronous peek into the source's cache. Returning a value resolves without an async load.
    ///
    /// `isRefresh` bypasses the peek and keeps the current value visible, without `loading`, while reloading, and on failure.
    ///
    /// `isRevalidation` peeks first, and on a miss keeps the current value visible while reloading, and on failure.
    /// Only call it while `state` holds the value for the current parameter, such as after a mutation, never on a parameter change.
    public func fetch(
        isRefresh: Bool = false,
        isRevalidation: Bool = false,
        cached: (() -> Value?)? = nil,
        operation: @escaping () async throws -> Value,
        onError: @escaping (any Error) -> Void,
        fileID: String = #fileID,
        function: String = #function
    ) {
        // Synchronous fast path, so a warm cache resolves in the caller's cycle and never flashes `.loading`
        if
            !isRefresh,
            let value: Value = cached?()
        {
            supersede()
            state = .success(value)
            return
        }

        let token: UInt64 = supersede()

        isRevalidating = isRevalidation && state.success != nil

        if
            !isRefresh,
            !isRevalidating
        {
            startLoad(fileID: fileID, function: function)
        }

        task = Task {
            defer {
                if token == activeToken {
                    task = nil
                }
            }

            let value: Value
            do {
                value = try await operation()
                try Task.checkCancellation()

            } catch let error where error is CancellationError || (error as? URLError)?.code == .cancelled {
                // A superseded load leaves `state` to its successor. A cancelled refresh or revalidation keeps the value
                // already shown, as it never replaced it with `loading`, and a cancelled first load returns to `idle`
                if token == activeToken {
                    if state.is(.loading) {
                        state = .idle
                    }

                    isRevalidating = false

                    endLoad(result: .cancellation)
                }

                return

            } catch {
                if token == activeToken {
                    // A failed refresh or revalidation keeps the value already shown
                    if
                        !(isRefresh || isRevalidation) ||
                        state.success == nil
                    {
                        state = .failure(error)
                    }

                    isRevalidating = false

                    endLoad(result: .failure)

                    onError(error)
                }

                return
            }

            if token == activeToken {
                state = .success(value)
                isRevalidating = false

                endLoad(result: .success)
            }
        }
    }

    /// Drives `state` from `operation`, and returns the value and rethrows.
    ///
    /// Use it to run several loaders together and await them, such as `async let` in a pull-to-refresh.
    ///
    /// `isRefresh` keeps the current value visible, without `loading`, while reloading, and on failure.
    ///
    /// A cancelled load, including `URLError.cancelled`, throws `CancellationError`. It leaves `state` to the load that
    /// superseded it, returns to `idle` only while it is its own `loading`, and keeps the value a cancelled refresh was showing.
    @discardableResult
    public func fetch(
        isRefresh: Bool = false,
        operation: () async throws -> Value,
        fileID: String = #fileID,
        function: String = #function
    ) async throws -> Value {
        let token: UInt64 = supersede()

        if !isRefresh {
            startLoad(fileID: fileID, function: function)
        }

        let value: Value
        do {
            value = try await operation()
            try Task.checkCancellation()

        } catch let error where error is CancellationError || (error as? URLError)?.code == .cancelled {
            if token == activeToken {
                // A cancelled refresh leaves the value already shown, as it never replaced it with `loading`
                if state.is(.loading) {
                    state = .idle
                }

                endLoad(result: .cancellation)
            }

            throw CancellationError()

        } catch {
            if token == activeToken {
                if !isRefresh || state.success == nil { // A failed refresh keeps the value already shown
                    state = .failure(error)
                }

                endLoad(result: .failure)
            }

            throw error
        }

        if token == activeToken {
            state = .success(value)

            endLoad(result: .success)
        }

        return value
    }

    /// Cancels the current load and returns to `idle`, so that `View.autoLoad(_:isEnabled:perform:)` loads again.
    public func reset() {
        supersede()
        state = .idle
    }

    // MARK: Helpers
    @discardableResult
    private func supersede() -> UInt64 {
        task?.cancel()
        task = nil

        isRevalidating = false

        endLoad(result: .cancellation)

        activeToken &+= 1

        return activeToken
    }

    private func startLoad(fileID: String, function: String) {
        activeLoad = DataStateLoadTracker.shared.start(fileID: fileID, function: function)
        state = .loading
    }

    private func endLoad(result: DataStateLoad.Result) {
        guard let activeLoad else { return }
        self.activeLoad = nil

        DataStateLoadTracker.shared.end(activeLoad, result: result)
    }
}
