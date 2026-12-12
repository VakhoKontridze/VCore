//
//  FetchDataStateTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct FetchDataStateTests {
    // MARK: Tests - Fetch
    @Test
    func writesSuccessWhenFetchSucceeds() async throws {
        let store: TestStore = .init()

        store.operation.succeed()

        #expect(try await store.fetchNumber() == 1)
        #expect(store.numberState.success == 1)
    }

    @Test
    func showsLoadingWhileFetching() async throws {
        let store: TestStore = .init()

        let task: Task<Int, any Error> = .init { try await store.fetchNumber() }
        try await store.operation.waitForCall(count: 1)

        #expect(store.numberState.toName() == .loading)

        store.operation.succeed()

        #expect(try await task.value == 1)
    }

    @Test
    func returnsStoredSuccessWithoutFetching() async throws {
        let store: TestStore = .init()
        store.numberState = .success(5)

        store.operation.succeed()

        #expect(try await store.fetchNumber() == 5)
        #expect(store.operation.callCount == 0)
    }

    @Test
    func failedFetchWritesFailure() async {
        let store: TestStore = .init()

        store.operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await store.fetchNumber()
        }

        #expect(store.numberState.toName() == .failure)
    }

    // MARK: Tests - Refresh
    @Test
    func refreshFetchesDespiteStoredSuccess() async throws {
        let store: TestStore = .init()
        store.numberState = .success(5)

        store.operation.succeed()

        #expect(try await store.fetchNumber(isRefresh: true) == 1)
        #expect(store.numberState.success == 1)
        #expect(store.operation.callCount == 1)
    }

    @Test
    func refreshKeepsStoredSuccessWhileFetching() async throws {
        let store: TestStore = .init()
        store.numberState = .success(5)

        let task: Task<Int, any Error> = .init { try await store.fetchNumber(isRefresh: true) }
        try await store.operation.waitForCall(count: 1)

        #expect(store.numberState.success == 5)

        store.operation.succeed()

        #expect(try await task.value == 1)
    }

    @Test
    func failedRefreshKeepsStoredSuccessAndThrows() async {
        let store: TestStore = .init()
        store.numberState = .success(5)

        store.operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await store.fetchNumber(isRefresh: true)
        }

        #expect(store.numberState.success == 5)
    }

    @Test
    func failedRefreshWithoutStoredSuccessWritesFailure() async {
        let store: TestStore = .init()

        store.operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await store.fetchNumber(isRefresh: true)
        }

        #expect(store.numberState.toName() == .failure)
    }

    // MARK: Tests - Cancellation
    @Test
    func resetFetchReturnsToIdleWhenItFails() async throws {
        let store: TestStore = .init()

        let task: Task<Int, any Error> = .init { try await store.fetchNumber() }
        try await store.operation.waitForCall(count: 1)
        #expect(store.numberState.toName() == .loading)

        store.fetchNumberTask.reset(cancelForAllWaiters: true)
        store.operation.fail()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(store.numberState.toName() == .idle)
    }

    @Test
    func cancelledFetchKeepsStateWrittenAfterReset() async throws {
        let store: TestStore = .init()

        let task: Task<Int, any Error> = .init { try await store.fetchNumber() }
        try await store.operation.waitForCall(count: 1)

        store.fetchNumberTask.reset(cancelForAllWaiters: true)
        store.numberState = .success(9)
        store.operation.succeed()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(store.numberState.success == 9)
    }

    @Test
    func cancelledRefreshKeepsStoredSuccess() async throws {
        let store: TestStore = .init()
        store.numberState = .success(5)

        let task: Task<Int, any Error> = .init { try await store.fetchNumber(isRefresh: true) }
        try await store.operation.waitForCall(count: 1)

        store.fetchNumberTask.reset(cancelForAllWaiters: true)
        store.operation.succeed()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(store.numberState.success == 5)
    }

    @Test
    func cancelledURLSessionRequestThrowsCancellationErrorAndReturnsToIdle() async {
        let store: TestStore = .init()

        await #expect(throws: CancellationError.self) {
            try await store.fetchNumber(fetch: { throw URLError(.cancelled) })
        }

        #expect(store.numberState.toName() == .idle)
    }

    // MARK: Tests - Keyed Fetch
    @Test
    func keyedFetchKeepsOneStatePerKey() async throws {
        let store: TestStore = .init()

        store.operation.succeed()

        #expect(try await store.fetchNumber(key: 1) == 1)
        #expect(try await store.fetchNumber(key: 2) == 2)

        #expect(store.numberStates[1]?.success == 1)
        #expect(store.numberStates[2]?.success == 2)
    }

    @Test
    func keyedFetchShowsLoadingForItsKeyOnly() async throws {
        let store: TestStore = .init()

        let task: Task<Int, any Error> = .init { try await store.fetchNumber(key: 1) }
        try await store.operation.waitForCall(count: 1)

        #expect(store.numberStates[1]?.toName() == .loading)
        #expect(store.numberStates[2] == nil)

        store.operation.succeed()

        #expect(try await task.value == 1)
    }

    @Test
    func keyedFetchReturnsStoredSuccessOfItsKeyWithoutFetching() async throws {
        let store: TestStore = .init()
        store.numberStates[1] = .success(5)

        store.operation.succeed()

        #expect(try await store.fetchNumber(key: 1) == 5)
        #expect(store.operation.callCount == 0)

        #expect(try await store.fetchNumber(key: 2) == 2)
        #expect(store.operation.callCount == 1)
    }

    @Test
    func failedKeyedFetchWritesFailure() async {
        let store: TestStore = .init()

        store.operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await store.fetchNumber(key: 1)
        }

        #expect(store.numberStates[1]?.toName() == .failure)
    }

    @Test
    func failedKeyedRefreshKeepsStoredSuccessAndThrows() async {
        let store: TestStore = .init()
        store.numberStates[1] = .success(5)

        store.operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await store.fetchNumber(key: 1, isRefresh: true)
        }

        #expect(store.numberStates[1]?.success == 5)
    }

    @Test
    func resetKeyedFetchReturnsToIdleWhenItFails() async throws {
        let store: TestStore = .init()

        let task: Task<Int, any Error> = .init { try await store.fetchNumber(key: 1) }
        try await store.operation.waitForCall(count: 1)
        #expect(store.numberStates[1]?.toName() == .loading)

        store.fetchKeyedNumberTask.reset(key: 1, cancelForAllWaiters: true)
        store.operation.fail()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(store.numberStates[1]?.toName() == .idle)
    }

    @Test
    func cancelledKeyedRefreshKeepsStoredSuccess() async throws {
        let store: TestStore = .init()
        store.numberStates[1] = .success(5)

        let task: Task<Int, any Error> = .init {
            try await store.fetchNumber(key: 1, isRefresh: true)
        }

        try await store.operation.waitForCall(count: 1)

        store.fetchKeyedNumberTask.reset(key: 1, cancelForAllWaiters: true)
        store.operation.succeed()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(store.numberStates[1]?.success == 5)
    }

    @Test
    func cancelledKeyedURLSessionRequestThrowsCancellationErrorAndReturnsToIdle() async {
        let store: TestStore = .init()

        await #expect(throws: CancellationError.self) {
            try await store.fetchNumber(key: 1, fetch: { throw URLError(.cancelled) })
        }

        #expect(store.numberStates[1]?.toName() == .idle)
    }

    // MARK: Types
    // The operation returns `1` for the unkeyed fetch, and the key for the keyed one
    private final class TestStore {
        // MARK: Properties
        let operation: HeldOperation = .init()

        var numberState: DataState<Int, any Error> = .idle
        let fetchNumberTask: ManagedTask<Int> = .init()

        var numberStates: [Int: DataState<Int, any Error>] = [:]
        let fetchKeyedNumberTask: KeyedManagedTask<Int, Int> = .init()

        // MARK: Operations
        func fetchNumber(
            isRefresh: Bool = false,
            fetch: (@MainActor @Sendable () async throws -> Int)? = nil
        ) async throws -> Int {
            try await fetchDataState(
                object: self,
                state: \.numberState,
                task: fetchNumberTask,
                isRefresh: isRefresh,
                fetch: {
                    if let fetch {
                        return try await fetch()
                    }

                    return try await self.operation.run(1)
                }
            )
        }

        func fetchNumber(
            key: Int,
            isRefresh: Bool = false,
            fetch: (@MainActor @Sendable () async throws -> Int)? = nil
        ) async throws -> Int {
            try await fetchDataState(
                object: self,
                states: \.numberStates,
                key: key,
                task: fetchKeyedNumberTask,
                isRefresh: isRefresh,
                fetch: {
                    if let fetch {
                        return try await fetch()
                    }

                    return try await self.operation.run(key)
                }
            )
        }
    }
}
