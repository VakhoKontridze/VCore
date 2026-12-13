//
//  CachedManagedTaskTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct CachedManagedTaskTests {
    // MARK: Tests - Run
    @Test
    func cachesFirstResultAndReusesIt() async throws {
        let managedTask: CachedManagedTask<Int> = .init()

        #expect(managedTask.value == nil)
        #expect(try await managedTask.run { 1 } == 1)
        #expect(try await managedTask.run { 2 } == 1)
        #expect(managedTask.value == 1)
    }

    @Test
    func sharesOneOperationBetweenConcurrentCalls() async throws {
        let managedTask: CachedManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let firstWaiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(2) }
        }

        await Task.settle()

        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 1)
        #expect(operation.callCount == 1)
        #expect(managedTask.value == 1)
    }

    @Test
    func doesNotCacheFailure() async throws {
        let managedTask: CachedManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await managedTask.run { try await operation.run(1) }
        }

        #expect(managedTask.value == nil)
        #expect(try await managedTask.run { 2 } == 2)
    }

    // MARK: Tests - Seed
    @Test
    func seedFillsEmptyCache() async throws {
        let managedTask: CachedManagedTask<Int> = .init()

        managedTask.seed(value: 1)

        #expect(managedTask.value == 1)
        #expect(try await managedTask.run { 2 } == 1)
    }

    @Test
    func seedKeepsCachedValue() async throws {
        let managedTask: CachedManagedTask<Int> = .init()

        #expect(try await managedTask.run { 1 } == 1)

        managedTask.seed(value: 2)

        #expect(managedTask.value == 1)
    }

    // MARK: Tests - Reset
    @Test
    func resetClearsCacheWhenAsked() async throws {
        let managedTask: CachedManagedTask<Int> = .init()

        #expect(try await managedTask.run { 1 } == 1)

        managedTask.reset(cancelForAllWaiters: true, clearCache: true)

        #expect(managedTask.value == nil)
        #expect(try await managedTask.run { 2 } == 2)
    }

    @Test
    func resetKeepsCacheWhenNotAsked() async throws {
        let managedTask: CachedManagedTask<Int> = .init()

        #expect(try await managedTask.run { 1 } == 1)

        managedTask.reset(cancelForAllWaiters: true, clearCache: false)

        #expect(managedTask.value == 1)
    }

    @Test
    func resetCancelsOperationInFlightWithoutCachingIt() async throws {
        let managedTask: CachedManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: true, clearCache: false)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await waiter.value }
        #expect(managedTask.value == nil)
    }

    // A value read before the reset may predate whatever the reset was for
    @Test
    func resetKeepsOperationInFlightWithoutCachingIt() async throws {
        let managedTask: CachedManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: false, clearCache: true)
        operation.succeed()

        #expect(try await waiter.value == 1)
        #expect(managedTask.value == nil)
    }

    @Test
    func cachesLaterOperationOverOneKeptByReset() async throws {
        let managedTask: CachedManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: false, clearCache: true)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run { try await laterOperation.run(2) }
        }

        try await laterOperation.waitForCall(count: 1)

        laterOperation.succeed()
        #expect(try await laterWaiter.value == 2)

        operation.succeed()

        #expect(try await waiter.value == 1)
        #expect(managedTask.value == 2)
    }

    // MARK: Types
    private typealias WaiterTask = Task<Int, any Error>
}
