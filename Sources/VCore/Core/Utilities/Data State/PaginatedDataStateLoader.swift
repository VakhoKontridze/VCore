//
//  PaginatedDataStateLoader.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/10/26.
//

import Foundation
public import Observation

/// Loader that holds a `PaginatedDataState` that pages through a cursor-based list for one `Request`, such as a browse scope and its filters.
///
/// Every page runs through one `ManagedTask`, so overlapping triggers join the page in flight.
/// A refresh or a reset supersedes it, and a superseded page that completes late is dropped.
///
/// Rows are deduplicated by `id` when a page is appended, as a keyset list may repeat a row that moved between pages.
/// A failed later page keeps every loaded row and stops auto-paging until `retry(onError:)`.
/// A refresh keeps the loaded rows on screen until its first page lands, and keeps them when it fails.
///
/// Page that shows `loading` is reported to `DataStateLoadTracker`, with `fileID` and `function` of the initializer's caller.
///
///     @State private var listLoader: PaginatedDataStateLoader<Item, Filter, String> = .init(
///         request: Filter(),
///         pageSize: 20,
///         fetch: { (filter, cursor, limit) in
///             let page: ItemPage = try await itemRepository.fetchItems(filter: filter, cursor: cursor, limit: limit)
///
///             return PaginatedDataStateLoaderPage(
///                 items: page.items,
///                 nextCursor: page.nextCursor,
///                 total: page.total
///             )
///         }
///     )
///
///     var body: some View {
///         listView
///             .autoLoad(
///                 loader: listLoader,
///                 onError: { onError($0) }
///             )
///             .onChange(of: filter) { listLoader.reset(request: filter) }
///     }
///
///     private func onReachBottom() {
///         guard listLoader.state.isPaginationEnabled else { return }
///
///         listLoader.load(
///             .onPaginate,
///             onError: { onError($0) }
///         )
///     }
///
@Observable
public final class PaginatedDataStateLoader<Element, Request, Cursor>
    where
        Element: Identifiable & Sendable,
        Cursor: Equatable & Sendable
{
    // MARK: Properties
    /// State.
    public private(set) var state: State = .init()

    /// Request of the current list.
    public private(set) var request: Request

    // Tells `View.autoLoad(loader:isEnabled:onError:)` of a reset that leaves `state` as the last render saw it, as one right after a load starts
    private(set) var resetCount: UInt64 = 0

    @ObservationIgnored private let pageSize: Int
    @ObservationIgnored private let fetch: @MainActor (_ request: Request, _ cursor: Cursor?, _ pageSize: Int) async throws -> PaginatedDataStateLoaderPage<Element, Cursor>

    @ObservationIgnored private let fileID: String
    @ObservationIgnored private let function: String

    // Bumped by a refresh or a reset, so only the newest page may write `state`
    @ObservationIgnored private var activeToken: UInt64 = 0

    @ObservationIgnored private var activeLoad: DataStateLoad? // The page's in flight, while it shows `loading`

    // MARK: Properties - Subscriptions
    @ObservationIgnored private let fetchPageTask: ManagedTask<[Element]> = .init()
    @ObservationIgnored private var loadTask: Task<Void, Never>? // Spawns the waiter on `fetchPageTask` for the synchronous `load(_:onError:)`

    // MARK: Initializers
    /// Initializes `PaginatedDataStateLoader`.
    ///
    /// `fetch` takes the request, the cursor of the page, which is `nil` for the first one, and the page size.
    public init(
        request: Request,
        pageSize: Int,
        fetch: @escaping @MainActor (_ request: Request, _ cursor: Cursor?, _ pageSize: Int) async throws -> PaginatedDataStateLoaderPage<Element, Cursor>,
        fileID: String = #fileID,
        function: String = #function
    ) {
        self.request = request
        self.pageSize = pageSize
        self.fetch = fetch
        self.fileID = fileID
        self.function = function
    }

    // MARK: Operations
    /// Loads a page.
    ///
    /// Call it from `View`. Overlapping calls are dropped, except a refresh, which supersedes the page in flight.
    public func load(
        _ source: FetchSource,
        onError: (@MainActor (any Error) -> Void)? = nil
    ) {
        if source == .onRefresh {
            supersede()

        } else {
            guard
                loadTask == nil,
                canLoad(source: source)
            else {
                return
            }
        }

        let token: UInt64 = activeToken

        loadTask = Task {
            defer {
                if token == activeToken {
                    loadTask = nil
                }
            }

            do {
                try Task.checkCancellation() // A load superseded before it starts would otherwise still send its request

                try await performLoad(source: source)
                try Task.checkCancellation()

            } catch is CancellationError {
                return

            } catch {
                onError?(error)
            }
        }
    }

    /// Loads a page, and returns the rows and rethrows.
    @discardableResult
    public func load(_ source: FetchSource) async throws -> [Element] {
        if source == .onRefresh {
            supersede()
        }

        return try await performLoad(source: source)
    }

    /// Re-runs the failed page with the source that started it, and turns auto-paging back on.
    public func retry(
        onError: (@MainActor (any Error) -> Void)? = nil
    ) {
        guard prepareRetry() else { return }

        load(state.fetchSource ?? .onLoad, onError: onError)
    }

    /// Re-runs the failed page with the source that started it, turns auto-paging back on, and returns the rows and rethrows.
    @discardableResult
    public func retry() async throws -> [Element] {
        guard prepareRetry() else { return state.success }

        return try await load(state.fetchSource ?? .onLoad)
    }

    /// Starts a new list, such as after a changed filter or query.
    public func reset(request: Request) {
        supersede()

        self.request = request
        state.reset()

        resetCount &+= 1
    }

    // MARK: Helpers
    private func canLoad(source: FetchSource) -> Bool {
        switch source {
        case .onLoad:
            state.cursorState.is(.unknown) && !state.nextPageState.is(.failure)

        case .onRefresh:
            true

        case .onPaginate:
            state.cursorState.cursor != nil && !state.nextPageState.is(.failure)

        case .onDetectSmallContent:
            state.cursorState.cursor != nil && !state.nextPageState.is(.failure)
        }
    }

    @discardableResult
    private func performLoad(source: FetchSource) async throws -> [Element] {
        guard canLoad(source: source) else { return state.success }

        return try await fetchPageTask.run { @MainActor in
            let token: UInt64 = activeToken

            let isRefresh: Bool = source == .onRefresh
            let isListLoaded: Bool = !state.cursorState.is(.unknown)
            let isReplacing: Bool = isRefresh || !isListLoaded

            let cursor: Cursor? = isReplacing ? nil : state.cursorState.cursor

            let previousNextPageState: State.NextPageState = state.nextPageState

            state.fetchSource = source

            if
                isRefresh,
                isListLoaded
            {
                state.nextPageState = .idle // Rows stay visible, so the refresh shows no footer spinner

            } else {
                activeLoad = DataStateLoadTracker.shared.start(fileID: fileID, function: function)
                state.nextPageState = .loading
            }

            let page: PaginatedDataStateLoaderPage<Element, Cursor>
            do {
                page = try await fetch(request, cursor, pageSize)
                try Task.checkCancellation()

            } catch let error as CancellationError {
                if
                    token == activeToken,
                    state.nextPageState.is(.loading)
                {
                    state.nextPageState = .idle
                    endLoad(result: .cancellation)
                }

                throw error

            } catch {
                // A superseded fetch's error belongs to a list no longer shown.
                // A fetch that bypasses the network layer may report its cancellation as URLSession's `URLError.cancelled`.
                if
                    token != activeToken ||
                    (error as? URLError)?.code == .cancelled
                {
                    if
                        token == activeToken,
                        state.nextPageState.is(.loading)
                    {
                        state.nextPageState = .idle
                        endLoad(result: .cancellation)
                    }

                    throw CancellationError()
                }

                // A failed refresh of a loaded list keeps it, with the footer it had before. The caller still gets the error to report.
                if
                    isRefresh,
                    isListLoaded
                {
                    state.nextPageState = previousNextPageState

                } else {
                    state.nextPageState = .failure(error)
                    endLoad(result: .failure)
                }

                throw error
            }

            let rows: [Element] = isReplacing ? [] : state.success
            var ids: Set<Element.ID> = .init(rows.map { $0.id })

            state.success = rows + page.items.filter { ids.insert($0.id).inserted }
            state.cursorState = .value(page.nextCursor)
            state.total = page.total
            state.nextPageState = .idle

            endLoad(result: .success)

            return state.success
        }
    }

    private func prepareRetry() -> Bool {
        guard state.nextPageState.is(.failure) else { return false }

        state.nextPageState = .idle

        return true
    }

    private func supersede() {
        loadTask?.cancel()
        loadTask = nil

        fetchPageTask.reset(cancelForAllWaiters: true)

        endLoad(result: .cancellation)

        activeToken &+= 1
    }

    private func endLoad(result: DataStateLoad.Result) {
        guard let activeLoad else { return }
        self.activeLoad = nil

        DataStateLoadTracker.shared.end(activeLoad, result: result)
    }

    // MARK: Types
    /// State.
    public typealias State = PaginatedDataState<Element, any Error, FetchSource, Cursor>

    /// Source that triggers a fetch.
    nonisolated public enum FetchSource: Sendable {
        /// First page.
        case onLoad

        /// Pull-to-refresh, that reloads the list from its first page.
        case onRefresh

        /// Next page, such as when the end of the list is reached.
        case onPaginate

        /// Next page, when the loaded rows don't fill the screen.
        case onDetectSmallContent
    }
}

/// Page that `PaginatedDataStateLoader` fetches.
@MemberwiseInitializable(
    parameterDefaultValues: ["*": .omit],
    comment: "/// Initializes `PaginatedDataStateLoaderPage`."
)
nonisolated public struct PaginatedDataStateLoaderPage<Element, Cursor> {
    /// Rows.
    public let items: [Element]

    /// Cursor of the next page. `nil` at the end of the list.
    public let nextCursor: Cursor?

    /// Total number of rows, if known.
    public let total: Int?
}

nonisolated extension PaginatedDataStateLoaderPage: Equatable where Element: Equatable, Cursor: Equatable {}
nonisolated extension PaginatedDataStateLoaderPage: Sendable where Element: Sendable, Cursor: Sendable {}
