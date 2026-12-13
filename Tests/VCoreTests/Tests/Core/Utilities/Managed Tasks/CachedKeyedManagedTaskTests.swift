//
//  CachedKeyedManagedTaskTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct CachedKeyedManagedTaskTests {
    // MARK: Tests - Run
    @Test
    func cachesFirstResultPerKeyAndReusesIt() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        #expect(managedTask.value(key: 1) == nil)
        #expect(try await managedTask.run(key: 1) { 1 } == 1)
        #expect(try await managedTask.run(key: 1) { 2 } == 1)
        #expect(try await managedTask.run(key: 2) { 3 } == 3)

        #expect(managedTask.value(key: 1) == 1)
        #expect(managedTask.value(key: 2) == 3)
        #expect(managedTask.values == [1: 1, 2: 3])
    }

    @Test
    func sharesOneOperationBetweenConcurrentCallsForOneKey() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let firstWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(2) }
        }

        await Task.settle()

        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 1)
        #expect(operation.callCount == 1)
        #expect(managedTask.value(key: 1) == 1)
    }

    @Test
    func doesNotCacheFailure() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        #expect(managedTask.value(key: 1) == nil)
        #expect(try await managedTask.run(key: 1) { 2 } == 2)
    }

    // MARK: Tests - Seed
    @Test
    func seedFillsEmptyCacheOfItsKeyOnly() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        managedTask.seed(key: 1, value: 1)

        #expect(managedTask.values == [1: 1])
        #expect(try await managedTask.run(key: 1) { 2 } == 1)
        #expect(try await managedTask.run(key: 2) { 3 } == 3)
    }

    @Test
    func seedKeepsCachedValue() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        #expect(try await managedTask.run(key: 1) { 1 } == 1)

        managedTask.seed(key: 1, value: 2)

        #expect(managedTask.value(key: 1) == 1)
    }

    // MARK: Tests - Reset
    @Test
    func resetClearsCacheOfItsKeyOnly() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        #expect(try await managedTask.run(key: 1) { 1 } == 1)
        #expect(try await managedTask.run(key: 2) { 2 } == 2)

        managedTask.reset(key: 1, cancelForAllWaiters: true, clearCache: true)

        #expect(managedTask.values == [2: 2])
        #expect(try await managedTask.run(key: 1) { 3 } == 3)
    }

    @Test
    func resetKeepsCacheWhenNotAsked() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        #expect(try await managedTask.run(key: 1) { 1 } == 1)

        managedTask.reset(key: 1, cancelForAllWaiters: true, clearCache: false)

        #expect(managedTask.value(key: 1) == 1)
    }

    @Test
    func resetCancelsOperationInFlightWithoutCachingIt() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: true, clearCache: false)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await waiter.value }
        #expect(managedTask.values.isEmpty)
    }

    // A value read before the reset may predate whatever the reset was for
    @Test
    func resetKeepsOperationInFlightWithoutCachingIt() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: false, clearCache: true)
        operation.succeed()

        #expect(try await waiter.value == 1)
        #expect(managedTask.values.isEmpty)
    }

    @Test
    func cachesLaterOperationOverOneKeptByReset() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: false, clearCache: true)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await laterOperation.run(2) }
        }

        try await laterOperation.waitForCall(count: 1)

        laterOperation.succeed()
        #expect(try await laterWaiter.value == 2)

        operation.succeed()

        #expect(try await waiter.value == 1)
        #expect(managedTask.value(key: 1) == 2)
    }

    @Test
    func resetOfOneKeyCachesOperationOfAnother() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 2) { try await operation.run(2) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: false, clearCache: true)
        operation.succeed()

        #expect(try await waiter.value == 2)
        #expect(managedTask.values == [2: 2])
    }

    @Test
    func cachesLaterOperationOverOneKeptByResetAll() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.resetAll(cancelForAllWaiters: false, clearCache: true)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await laterOperation.run(2) }
        }

        try await laterOperation.waitForCall(count: 1)

        laterOperation.succeed()
        #expect(try await laterWaiter.value == 2)

        operation.succeed()

        #expect(try await waiter.value == 1)
        #expect(managedTask.value(key: 1) == 2)
    }

    @Test
    func resetAllKeepsOperationsInFlightWithoutCachingThem() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.resetAll(cancelForAllWaiters: false, clearCache: true)
        operation.succeed()

        #expect(try await waiter.value == 1)
        #expect(managedTask.values.isEmpty)
    }

    @Test
    func resetAllClearsCacheOfEveryKeyWhenAsked() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        #expect(try await managedTask.run(key: 1) { 1 } == 1)
        #expect(try await managedTask.run(key: 2) { 2 } == 2)

        managedTask.resetAll(cancelForAllWaiters: true, clearCache: true)

        #expect(managedTask.values.isEmpty)
    }

    @Test
    func resetAllKeepsCacheWhenNotAsked() async throws {
        let managedTask: CachedKeyedManagedTask<Int, Int> = .init()

        #expect(try await managedTask.run(key: 1) { 1 } == 1)
        #expect(try await managedTask.run(key: 2) { 2 } == 2)

        managedTask.resetAll(cancelForAllWaiters: true, clearCache: false)

        #expect(managedTask.values == [1: 1, 2: 2])
    }

    // MARK: Types
    private typealias WaiterTask = Task<Int, any Error>
}
