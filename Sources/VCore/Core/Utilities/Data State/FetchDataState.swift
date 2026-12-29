//
//  FetchDataState.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 20/10/26.
//

import Foundation

/// Fills `DataState` at `state` from `fetch`, deduplicated through `task`.
///
/// Stored `success` is returned without a fetch, unless `isRefresh` is set.
/// Refresh skips `loading`, so the stored value stays visible while reloading, and after a failure.
///
/// Cancelled run resets state to `idle` only while it's still its own `loading`, and never writes `failure`.
/// Failed refresh keeps a value that is already shown, and still throws.
///
/// Run that shows `loading` is reported to `DataStateLoadTracker`, with the caller's `fileID` and `function`.
///
///     func fetchCurrentUser(isRefresh: Bool = false) async throws -> User {
///         try await fetchDataState(
///             object: self,
///             state: \.currentUserState,
///             task: fetchCurrentUserTask,
///             isRefresh: isRefresh,
///             fetch: { try await userRepository.fetchCurrentUser() }
///         )
///     }
///
public func fetchDataState<Object, Success>(
    object: Object,
    state: ReferenceWritableKeyPath<Object, DataState<Success, any Error>>,
    task: ManagedTask<Success>,
    isRefresh: Bool = false,
    @_implicitSelfCapture fetch: @escaping @MainActor @Sendable () async throws -> Success,
    fileID: String = #fileID,
    function: String = #function
) async throws -> Success
    where
        Object: AnyObject & Sendable,
        Success: Sendable
{
    if
        !isRefresh,
        let success: Success = object[keyPath: state].success
    {
        return success
    }

    return try await task.run { @MainActor in
        let load: DataStateLoad?
        if isRefresh {
            load = nil
        } else {
            load = DataStateLoadTracker.shared.start(fileID: fileID, function: function)
            object[keyPath: state] = .loading
        }

        let success: Success
        do {
            do {
                success = try await fetch()

            } catch {
                try Task.checkCancellation() // A reset cancels this run, whose `fetch` may still fail with an error of its own

                throw error
            }

            try Task.checkCancellation()

        } catch let error where error is CancellationError || (error as? URLError)?.code == .cancelled {
            // A reset followed by a write-through, or a refresh, leaves a state that this cancelled run doesn't own
            if object[keyPath: state].is(.loading) {
                object[keyPath: state] = .idle
            }

            if let load {
                DataStateLoadTracker.shared.end(load, result: .cancellation)
            }

            throw CancellationError()

        } catch {
            // A failed refresh keeps the value already shown. The caller still gets the error to report.
            if !isRefresh || object[keyPath: state].success == nil {
                object[keyPath: state] = .failure(error)
            }

            if let load {
                DataStateLoadTracker.shared.end(load, result: .failure)
            }

            throw error
        }

        object[keyPath: state] = .success(success)

        if let load {
            DataStateLoadTracker.shared.end(load, result: .success)
        }

        return success
    }
}

/// Fills `DataState` at `key` in `states` from `fetch`, deduplicated per key through `task`.
///
/// Stored `success` is returned without a fetch, unless `isRefresh` is set.
/// Refresh skips `loading`, so the stored value stays visible while reloading, and after a failure.
/// Key with no state reads as `idle`.
///
/// Run that shows `loading` is reported to `DataStateLoadTracker`, with the caller's `fileID` and `function`.
///
///     func fetchProject(id: String, isRefresh: Bool = false) async throws -> Project {
///         try await fetchDataState(
///             object: self,
///             states: \.projectStates,
///             key: id,
///             task: fetchProjectTask,
///             isRefresh: isRefresh,
///             fetch: { try await projectRepository.fetchProject(id: id) }
///         )
///     }
///
public func fetchDataState<Object, Key, Success>(
    object: Object,
    states: ReferenceWritableKeyPath<Object, [Key: DataState<Success, any Error>]>,
    key: Key,
    task: KeyedManagedTask<Key, Success>,
    isRefresh: Bool = false,
    @_implicitSelfCapture fetch: @escaping @MainActor @Sendable () async throws -> Success,
    fileID: String = #fileID,
    function: String = #function
) async throws -> Success
    where
        Object: AnyObject & Sendable,
        Key: Hashable & Sendable,
        Success: Sendable
{
    if
        !isRefresh,
        let success: Success = object[keyPath: states][key]?.success
    {
        return success
    }

    return try await task.run(key: key) { @MainActor in
        let load: DataStateLoad?
        if isRefresh {
            load = nil
        } else {
            load = DataStateLoadTracker.shared.start(fileID: fileID, function: function)
            object[keyPath: states][key] = .loading
        }

        let success: Success
        do {
            do {
                success = try await fetch()

            } catch {
                try Task.checkCancellation() // A reset cancels this run, whose `fetch` may still fail with an error of its own

                throw error
            }

            try Task.checkCancellation()

        } catch let error where error is CancellationError || (error as? URLError)?.code == .cancelled {
            // A reset followed by a write-through, or a refresh, leaves a state that this cancelled run doesn't own
            if object[keyPath: states][key]?.is(.loading) == true {
                object[keyPath: states][key] = .idle
            }

            if let load {
                DataStateLoadTracker.shared.end(load, result: .cancellation)
            }

            throw CancellationError()

        } catch {
            // A failed refresh keeps the value already shown. The caller still gets the error to report.
            if !isRefresh || object[keyPath: states][key]?.success == nil {
                object[keyPath: states][key] = .failure(error)
            }

            if let load {
                DataStateLoadTracker.shared.end(load, result: .failure)
            }

            throw error
        }

        object[keyPath: states][key] = .success(success)

        if let load {
            DataStateLoadTracker.shared.end(load, result: .success)
        }

        return success
    }
}
