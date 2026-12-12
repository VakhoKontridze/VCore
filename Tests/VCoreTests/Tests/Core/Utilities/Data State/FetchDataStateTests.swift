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
    // MARK: Tests
    @Test
    func failedFetchWritesFailure() async throws {
        let store: TestStore = .init()

        store.operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) { try await store.fetchNumber() }
        await #expect(throws: HeldOperation.OperationError.self) { try await store.fetchNumber(key: 1) }

        #expect(store.numberState.toName() == .failure)
        #expect(store.numberStates[1]?.toName() == .failure)
    }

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

    // MARK: Types
    private final class TestStore {
        // MARK: Properties
        let operation: HeldOperation = .init()

        var numberState: DataState<Int, any Error> = .idle
        let fetchNumberTask: ManagedTask<Int> = .init()

        var numberStates: [Int: DataState<Int, any Error>] = [:]
        let fetchKeyedNumberTask: KeyedManagedTask<Int, Int> = .init()

        // MARK: Operations
        func fetchNumber() async throws -> Int {
            try await fetchDataState(
                object: self,
                state: \.numberState,
                task: fetchNumberTask,
                fetch: { try await self.operation.run(1) }
            )
        }

        func fetchNumber(key: Int) async throws -> Int {
            try await fetchDataState(
                object: self,
                states: \.numberStates,
                key: key,
                task: fetchKeyedNumberTask,
                fetch: { try await self.operation.run(key) }
            )
        }
    }
}
