//
//  PaginatedDataStateLoaderTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/10/26.
//

import Foundation
import Testing
@testable import VCore

struct PaginatedDataStateLoaderTests {
    // MARK: Tests - Load
    @Test
    func deduplicatesOverlappingPages() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2, 3], nextCursor: "a")),
                .success(Self.page(ids: [3, 4, 5], nextCursor: "b"))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        try await loader.load(.onPaginate)

        #expect(loader.state.success.map { $0.id } == [1, 2, 3, 4, 5])
        #expect(fetcher.calls.map { $0.cursor } == [nil, "a"])
        #expect(fetcher.calls.map { $0.limit } == [Self.pageSize, Self.pageSize])
        #expect(loader.state.cursorState == .value("b"))
    }

    @Test
    func reachesEndOfList() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .success(Self.page(ids: [3], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        #expect(loader.state.isPaginationEnabled)

        try await loader.load(.onPaginate)
        #expect(loader.state.cursorState == .value(nil))
        #expect(!loader.state.isPaginationEnabled)
        #expect(!loader.state.isNextPageSpinnerVisible)

        try await loader.load(.onPaginate)
        #expect(fetcher.calls.count == 2)
        #expect(loader.state.success.map { $0.id } == [1, 2, 3])
    }

    @Test
    func loadsFirstPageOnlyOnce() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .success(Self.page(ids: [3], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        try await loader.load(.onLoad)

        #expect(fetcher.calls.count == 1)
        #expect(loader.state.success.map { $0.id } == [1, 2])
    }

    // MARK: Tests - Refresh
    @Test
    func keepsRowsDuringRefresh() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a", total: 10)),
                .success(Self.page(ids: [7, 8], nextCursor: "b", total: 12))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)

        fetcher.isHolding = true
        let refreshTask: Task<[Item], any Error> = .init { try await loader.load(.onRefresh) }
        try await fetcher.waitForCall(count: 2)

        #expect(loader.state.success.map { $0.id } == [1, 2])
        #expect(loader.state.contentGate.success?.map { $0.id } == [1, 2])
        #expect(loader.state.nextPageState.toName() == .idle)

        fetcher.release()
        _ = try await refreshTask.value

        #expect(fetcher.calls.map { $0.cursor } == [nil, nil])
        #expect(loader.state.success.map { $0.id } == [7, 8])
        #expect(loader.state.cursorState == .value("b"))
        #expect(loader.state.total == 12)
    }

    @Test
    func refreshSupersedesPageInFlight() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .success(Self.page(ids: [3, 4], nextCursor: "b")),
                .success(Self.page(ids: [5], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)

        fetcher.isHolding = true
        let paginateTask: Task<[Item], any Error> = .init { try await loader.load(.onPaginate) }
        try await fetcher.waitForCall(count: 2)

        fetcher.isHolding = false
        try await loader.load(.onRefresh)

        fetcher.release()
        _ = try? await paginateTask.value

        #expect(loader.state.success.map { $0.id } == [5])
        #expect(loader.state.cursorState == .value(nil))
        #expect(loader.state.nextPageState.toName() == .idle)
    }

    @Test
    func supersededRefreshThrowsCancellation() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .failure(URLError(.cancelled))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)

        fetcher.isHolding = true
        let refreshTask: Task<[Item], any Error> = .init { try await loader.load(.onRefresh) }
        try await fetcher.waitForCall(count: 2)

        loader.reset(request: "vegan")

        fetcher.release()

        await #expect(throws: CancellationError.self) {
            try await refreshTask.value
        }

        #expect(loader.state.nextPageState.toName() == .idle)
        #expect(loader.state.contentGate.toName() == .idle)
    }

    @Test
    func cancelledURLRequestThrowsCancellation() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .failure(URLError(.cancelled))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        await #expect(throws: CancellationError.self) {
            try await loader.load(.onLoad)
        }

        #expect(loader.state.nextPageState.toName() == .idle)
        #expect(loader.state.contentGate.toName() == .idle)
    }

    @Test
    func failedRefreshRestoresFailedPage() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .failure(PageFetcher.FetchError()),
                .failure(PageFetcher.FetchError())
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        _ = try? await loader.load(.onPaginate)
        #expect(loader.state.nextPageState.toName() == .failure)

        await #expect(throws: PageFetcher.FetchError.self) {
            try await loader.load(.onRefresh)
        }

        #expect(loader.state.nextPageState.toName() == .failure)
        #expect(loader.state.success.map { $0.id } == [1, 2])
        #expect(!loader.state.isPaginationEnabled)
    }

    // MARK: Tests - Retry
    @Test
    func keepsRowsAfterFailedPage() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .failure(PageFetcher.FetchError())
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)

        await #expect(throws: PageFetcher.FetchError.self) {
            try await loader.load(.onPaginate)
        }

        #expect(loader.state.nextPageState.toName() == .failure)
        #expect(loader.state.success.map { $0.id } == [1, 2])
        #expect(loader.state.contentGate.success?.map { $0.id } == [1, 2])
        #expect(!loader.state.isPaginationEnabled)

        try await loader.load(.onDetectSmallContent)
        #expect(fetcher.calls.count == 2) // Auto-paging stays off until a retry
    }

    @Test
    func retriesWithKeptSource() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .failure(PageFetcher.FetchError()),
                .success(Self.page(ids: [2, 3], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        _ = try? await loader.load(.onDetectSmallContent)
        #expect(loader.state.fetchSource == .onDetectSmallContent)

        try await loader.retry()

        #expect(fetcher.calls.map { $0.cursor } == [nil, "a", "a"])
        #expect(loader.state.fetchSource == .onDetectSmallContent)
        #expect(loader.state.nextPageState.toName() == .idle)
        #expect(loader.state.success.map { $0.id } == [1, 2, 3])
    }

    @Test
    func retriesFailedFirstPage() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .failure(PageFetcher.FetchError()),
                .success(Self.page(ids: [1], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        _ = try? await loader.load(.onLoad)
        #expect(loader.state.contentGate.toName() == .failure)

        try await loader.retry()
        #expect(loader.state.contentGate.success?.map { $0.id } == [1])
    }

    @Test
    func retriesFailedPageThroughSynchronousRetry() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .failure(PageFetcher.FetchError()),
                .success(Self.page(ids: [3], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        _ = try? await loader.load(.onPaginate)

        loader.retry(onError: nil)

        try await Task.waitUntil { loader.state.success.map { $0.id } == [1, 2, 3] }

        #expect(loader.state.nextPageState.toName() == .idle)
    }

    @Test
    func retryDoesNothingWithoutFailedPage() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .success(Self.page(ids: [3, 4], nextCursor: "b"))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)
        try await loader.load(.onPaginate)

        #expect(try await loader.retry().map { $0.id } == [1, 2, 3, 4])
        #expect(fetcher.calls.count == 2)
    }

    // MARK: Tests - Reset
    @Test
    func resetStartsNewList() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1], nextCursor: "a")),
                .success(Self.page(ids: [9], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        try await loader.load(.onLoad)

        loader.reset(request: "vegan")
        #expect(loader.state.contentGate.toName() == .idle)

        try await loader.load(.onLoad)

        #expect(fetcher.calls.map { $0.request } == ["all", "vegan"])
        #expect(fetcher.calls.map { $0.cursor } == [nil, nil])
        #expect(loader.state.success.map { $0.id } == [9])
    }

    @Test
    func resetRightAfterALoadStartsIsCountedAndLoadsTheNewList() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [9], nextCursor: nil))
            ]
        )

        let loader: Loader = fetcher.makeLoader()

        loader.load(.onLoad, onError: { _ in })
        loader.reset(request: "vegan") // `state` was never anything but `idle`

        #expect(loader.state.contentGate.toName() == .idle)
        #expect(loader.resetCount == 1)

        loader.load(.onLoad, onError: { _ in })
        loader.load(.onLoad, onError: { _ in })

        try await Task.waitUntil { loader.state.contentGate.toName() == .success }
        await Task.settle()

        #expect(fetcher.calls.map { $0.request } == ["vegan"])
        #expect(loader.state.success.map { $0.id } == [9])
    }

    // MARK: Tests - Synchronous Load
    @Test
    func reportsFailureThroughOnErrorOfSynchronousLoad() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .failure(PageFetcher.FetchError())
            ]
        )

        let loader: Loader = fetcher.makeLoader()
        var errors: [any Error] = []

        loader.load(.onLoad, onError: { errors.append($0) })

        try await Task.waitUntil { errors.count == 1 }

        #expect(errors.count == 1)
        #expect(loader.state.contentGate.toName() == .failure)
    }

    @Test
    func dropsSynchronousLoadWhileAnotherIsInFlight() async throws {
        let fetcher: PageFetcher = .init(
            results: [
                .success(Self.page(ids: [1, 2], nextCursor: "a")),
                .failure(PageFetcher.FetchError())
            ]
        )

        let loader: Loader = fetcher.makeLoader()
        var errors: [any Error] = []

        try await loader.load(.onLoad)

        fetcher.isHolding = true
        loader.load(.onPaginate, onError: { errors.append($0) })
        try await fetcher.waitForCall(count: 2)

        loader.load(.onPaginate, onError: { errors.append($0) })
        await Task.settle()

        fetcher.release()
        try await Task.waitUntil { !errors.isEmpty }
        await Task.settle()

        #expect(fetcher.calls.count == 2)
        #expect(errors.count == 1)
    }

    // MARK: Fixtures
    private static let pageSize: Int = 2

    private static func page(
        ids: [Int],
        nextCursor: String?,
        total: Int? = nil
    ) -> PaginatedDataStateLoaderPage<Item, String> {
        .init(
            items: ids.map { Item(id: $0) },
            nextCursor: nextCursor,
            total: total
        )
    }

    // MARK: Types
    private typealias Loader = PaginatedDataStateLoader<Item, String, String>

    nonisolated private struct Item: Identifiable, Equatable, Sendable {
        let id: Int
    }

    // Serves scripted results in order, and holds each call while `isHolding` is set, until `release()`
    private final class PageFetcher {
        // MARK: Properties
        private var results: [Result<PaginatedDataStateLoaderPage<Item, String>, any Error>]
        private(set) var calls: [Call] = []

        var isHolding: Bool = false
        private var heldContinuations: [CheckedContinuation<Void, Never>] = []

        // MARK: Initializers
        init(results: [Result<PaginatedDataStateLoaderPage<Item, String>, any Error>]) {
            self.results = results
        }

        // MARK: Operations
        func makeLoader() -> Loader {
            .init(
                request: "all",
                pageSize: PaginatedDataStateLoaderTests.pageSize,
                fetch: { [self] (request, cursor, limit) in
                    try await fetch(request: request, cursor: cursor, limit: limit)
                }
            )
        }

        func waitForCall(count: Int) async throws {
            let deadline: ContinuousClock.Instant = .now + .seconds(10)

            while ContinuousClock.now < deadline {
                if calls.count >= count { return }
                await Task.yield()
            }

            throw TimeoutError()
        }

        func release() {
            let continuations: [CheckedContinuation<Void, Never>] = heldContinuations
            heldContinuations = []

            for continuation in continuations {
                continuation.resume()
            }
        }

        private func fetch(
            request: String,
            cursor: String?,
            limit: Int
        ) async throws -> PaginatedDataStateLoaderPage<Item, String> {
            calls.append(Call(request: request, cursor: cursor, limit: limit))

            guard !results.isEmpty else { throw FetchError() }
            let result: Result<PaginatedDataStateLoaderPage<Item, String>, any Error> = results.removeFirst()

            if isHolding {
                await withCheckedContinuation { heldContinuations.append($0) }
            }

            return try result.get()
        }

        // MARK: Types
        nonisolated struct Call {
            let request: String
            let cursor: String?
            let limit: Int
        }

        nonisolated struct FetchError: BaseErrorProtocol {
            static let domain: String = "com.vakhtang-kontridze.vcore.tests.fetch"
            let code: Int = 1
            var description: String { "Fetch failed" }
        }

        nonisolated struct TimeoutError: BaseErrorProtocol {
            static let domain: String = "com.vakhtang-kontridze.vcore.tests.timeout"
            let code: Int = 1
            var description: String { "Fetch timed out" }
        }
    }
}
