//
//  DataStateLoadTrackerTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/12/26.
//

import Combine
import Foundation
import Testing
@testable import VCore

struct DataStateLoadTrackerTests {
    // MARK: Tests
    @Test
    func reportsStartAndEndWithTheSameLoad() {
        let tracker: DataStateLoadTracker = .init()

        var startedLoads: [DataStateLoad] = []
        var endedLoads: [DataStateLoad] = []
        var cancellables: Set<AnyCancellable> = []

        tracker.onStartSubject.sink { startedLoads.append($0) }.store(in: &cancellables)
        tracker.onEndSubject.sink { endedLoads.append($0.0) }.store(in: &cancellables)

        let load1: DataStateLoad = tracker.start(fileID: "Module/File.swift", function: "fetch()")
        let load2: DataStateLoad = tracker.start(fileID: "Module/File.swift", function: "fetch()")
        tracker.end(load2, result: .success)
        tracker.end(load1, result: .failure)

        #expect(load1.id != load2.id)
        #expect(load1.fileID == "Module/File.swift")
        #expect(load1.function == "fetch()")
        #expect(startedLoads == [load1, load2])
        #expect(endedLoads == [load2, load1])
    }

    // MARK: Tests - Fetch Data State
    @Test
    func fetchDataStateReportsLoadOfItsCaller() async throws {
        let recorder: LoadRecorder = .init()
        let store: TestStore = .init(fileID: recorder.fileID)

        let task: Task<Int, any Error> = .init { try await store.fetchNumber() }
        try await store.operation.waitForCall(count: 1)

        #expect(recorder.functions == ["fetchNumber(isRefresh:)"])
        #expect(recorder.results.isEmpty)

        store.operation.succeed()
        _ = try await task.value

        #expect(recorder.results == [.success])
    }

    @Test
    func fetchDataStateReportsNothingForStoredSuccessAndRefresh() async throws {
        let recorder: LoadRecorder = .init()
        let store: TestStore = .init(fileID: recorder.fileID)
        store.numberState = .success(5)
        store.operation.succeed()

        _ = try await store.fetchNumber()
        _ = try await store.fetchNumber(isRefresh: true)

        #expect(store.operation.callCount == 1)
        #expect(recorder.functions.isEmpty)
        #expect(recorder.results.isEmpty)
    }

    @Test
    func fetchDataStateReportsFailure() async {
        let recorder: LoadRecorder = .init()
        let store: TestStore = .init(fileID: recorder.fileID)
        store.operation.fail()

        _ = try? await store.fetchNumber()

        #expect(recorder.results == [.failure])
    }

    @Test
    func fetchDataStateReportsCancellationOfReset() async throws {
        let recorder: LoadRecorder = .init()
        let store: TestStore = .init(fileID: recorder.fileID)

        let task: Task<Int, any Error> = .init { try await store.fetchNumber() }
        try await store.operation.waitForCall(count: 1)

        store.fetchNumberTask.reset(cancelForAllWaiters: true)
        store.operation.succeed()
        _ = try? await task.value
        try await Task.waitUntil { !recorder.results.isEmpty }

        #expect(recorder.results == [.cancellation])
    }

    @Test
    func keyedFetchDataStateReportsEachKeysLoad() async throws {
        let recorder: LoadRecorder = .init()
        let store: TestStore = .init(fileID: recorder.fileID)
        store.operation.succeed()

        _ = try await store.fetchNumber(key: 1)
        _ = try await store.fetchNumber(key: 1)
        _ = try await store.fetchNumber(key: 2)

        #expect(recorder.functions == ["fetchNumber(key:)", "fetchNumber(key:)"])
        #expect(recorder.results == [.success, .success])
    }

    @Test
    func keyedFetchDataStateReportsFailure() async {
        let recorder: LoadRecorder = .init()
        let store: TestStore = .init(fileID: recorder.fileID)
        store.operation.fail()

        _ = try? await store.fetchNumber(key: 1)

        #expect(recorder.results == [.failure])
    }

    // MARK: Tests - Query Data State Loader
    @Test
    func queryLoaderReportsSupersededLoadAsCancelled() async throws {
        let recorder: LoadRecorder = .init()
        let loader: QueryDataStateLoader<Int> = .init()
        let operation1: HeldOperation = .init()
        let operation2: HeldOperation = .init()

        loader.fetch(operation: { try await operation1.run(1) }, onError: { _ in }, fileID: recorder.fileID)
        try await operation1.waitForCall(count: 1)

        loader.fetch(operation: { try await operation2.run(2) }, onError: { _ in }, fileID: recorder.fileID)
        try await operation2.waitForCall(count: 1)

        #expect(recorder.functions.count == 2)
        #expect(recorder.results == [.cancellation])

        operation1.succeed()
        operation2.succeed()
        try await Task.waitUntil { loader.state.success == 2 }
        await Task.settle()

        #expect(recorder.results == [.cancellation, .success])
    }

    @Test
    func queryLoaderReportsNothingForCachedValueRefreshAndRevalidation() async throws {
        let recorder: LoadRecorder = .init()
        let loader: QueryDataStateLoader<Int> = .init()

        loader.fetch(cached: { 1 }, operation: { 2 }, onError: { _ in }, fileID: recorder.fileID)
        loader.fetch(isRevalidation: true, operation: { 3 }, onError: { _ in }, fileID: recorder.fileID)
        try await Task.waitUntil { loader.state.success == 3 }
        try await loader.fetch(isRefresh: true, operation: { 4 }, fileID: recorder.fileID)

        #expect(loader.state.success == 4)
        #expect(recorder.functions.isEmpty)
        #expect(recorder.results.isEmpty)
    }

    @Test
    func queryLoaderReportsFailureBeforeOnError() async throws {
        let recorder: LoadRecorder = .init()
        let loader: QueryDataStateLoader<Int> = .init()

        var resultsInOnError: [DataStateLoad.Result]?

        loader.fetch(
            operation: { throw URLError(.badServerResponse) },
            onError: { _ in resultsInOnError = recorder.results },
            fileID: recorder.fileID
        )

        try await Task.waitUntil { resultsInOnError != nil }

        #expect(resultsInOnError == [.failure])
    }

    @Test
    func awaitedQueryLoaderReportsItsLoad() async {
        let recorder: LoadRecorder = .init()
        let loader: QueryDataStateLoader<Int> = .init()

        _ = try? await loader.fetch(operation: { 1 }, fileID: recorder.fileID)
        _ = try? await loader.fetch(operation: { throw URLError(.badServerResponse) }, fileID: recorder.fileID)
        _ = try? await loader.fetch(operation: { throw URLError(.cancelled) }, fileID: recorder.fileID)

        #expect(recorder.results == [.success, .failure, .cancellation])
    }

    @Test
    func queryLoaderReportsResetAsCancelledOnce() async throws {
        let recorder: LoadRecorder = .init()
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(operation: { try await operation.run(1) }, onError: { _ in }, fileID: recorder.fileID)
        try await operation.waitForCall(count: 1)

        loader.reset()
        loader.reset()
        operation.succeed()
        await Task.settle()

        #expect(recorder.results == [.cancellation])
    }

    // MARK: Tests - Paginated Data State Loader
    @Test
    func paginatedLoaderReportsPagesButNotRefreshOfLoadedList() async throws {
        let recorder: LoadRecorder = .init()

        let loader: PaginatedDataStateLoader<Item, String, String> = .init(
            request: "all",
            pageSize: 1,
            fetch: { (_, cursor, _) in
                PaginatedDataStateLoaderPage(items: [Item(id: cursor == nil ? 1 : 2)], nextCursor: "a", total: nil)
            },
            fileID: recorder.fileID
        )

        try await loader.load(.onLoad)
        try await loader.load(.onPaginate)
        #expect(recorder.results == [.success, .success])

        try await loader.load(.onRefresh)
        #expect(recorder.functions.count == 2)
        #expect(recorder.results == [.success, .success])
    }

    @Test
    func paginatedLoaderReportsFailureAndReset() async throws {
        let recorder: LoadRecorder = .init()
        let operation: HeldOperation = .init()

        let loader: PaginatedDataStateLoader<Item, String, String> = .init(
            request: "all",
            pageSize: 1,
            fetch: { (request, _, _) in
                if request == "failing" { throw URLError(.badServerResponse) }

                return PaginatedDataStateLoaderPage(items: [Item(id: try await operation.run(1))], nextCursor: nil, total: nil)
            },
            fileID: recorder.fileID
        )

        loader.load(.onLoad, onError: { _ in })
        try await operation.waitForCall(count: 1)
        #expect(recorder.results.isEmpty)

        loader.reset(request: "failing")
        #expect(recorder.results == [.cancellation])

        _ = try? await loader.load(.onLoad)
        operation.succeed()
        await Task.settle()

        #expect(recorder.results == [.cancellation, .failure])
    }

    // MARK: Types
    nonisolated private struct Item: Identifiable, Sendable {
        let id: Int
    }

    // Follows the shared tracker, which other suites report to as well, by a file ID of its own
    private final class LoadRecorder {
        // MARK: Properties
        let fileID: String = UUID().uuidString

        private(set) var functions: [String] = []
        private(set) var results: [DataStateLoad.Result] = []

        private var cancellables: Set<AnyCancellable> = []

        // MARK: Initializers
        init() {
            DataStateLoadTracker
                .shared
                .onStartSubject
                .sink { [weak self] load in
                    guard let self else { return }
                    guard load.fileID == fileID else { return }

                    functions.append(load.function)
                }
                .store(in: &cancellables)

            DataStateLoadTracker
                .shared
                .onEndSubject
                .sink { [weak self] (load, result) in
                    guard let self else { return }
                    guard load.fileID == fileID else { return }

                    results.append(result)
                }
                .store(in: &cancellables)
        }
    }

    private final class TestStore {
        // MARK: Properties
        let operation: HeldOperation = .init()
        private let fileID: String

        var numberState: DataState<Int, any Error> = .idle
        let fetchNumberTask: ManagedTask<Int> = .init()

        var numberStates: [Int: DataState<Int, any Error>] = [:]
        let fetchKeyedNumberTask: KeyedManagedTask<Int, Int> = .init()

        // MARK: Initializers
        init(fileID: String) {
            self.fileID = fileID
        }

        // MARK: Operations
        func fetchNumber(isRefresh: Bool = false) async throws -> Int {
            try await fetchDataState(
                object: self,
                state: \.numberState,
                task: fetchNumberTask,
                isRefresh: isRefresh,
                fetch: { try await self.operation.run(1) },
                fileID: fileID
            )
        }

        func fetchNumber(key: Int) async throws -> Int {
            try await fetchDataState(
                object: self,
                states: \.numberStates,
                key: key,
                task: fetchKeyedNumberTask,
                fetch: { try await self.operation.run(key) },
                fileID: fileID
            )
        }
    }
}
