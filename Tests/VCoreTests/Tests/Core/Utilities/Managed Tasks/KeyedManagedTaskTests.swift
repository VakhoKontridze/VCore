//
//  KeyedManagedTaskTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 17/3/26.
//

import Foundation
import Testing
@testable import VCore

struct KeyedManagedTaskTests {
    // MARK: Tests - Deduplication
    @Test
    func runsSequentialCallsIndependently() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()

        #expect(try await managedTask.run(key: 1) { 1 } == 1)
        #expect(try await managedTask.run(key: 1) { 2 } == 2)
    }

    @Test
    func sharesOneOperationBetweenConcurrentCallsForOneKey() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 1)
        #expect(operation.callCount == 1)
    }

    @Test
    func runsConcurrentCallsForDifferentKeysIndependently() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let firstWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run(key: 2) { try await operation.run(2) }
        }

        try await operation.waitForCall(count: 2)
        #expect(Set(managedTask.keys) == [1, 2])

        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 2)
    }

    @Test
    func passesOperationErrorToEveryWaiter() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) { try await firstWaiter.value }
        await #expect(throws: HeldOperation.OperationError.self) { try await secondWaiter.value }
    }

    // MARK: Tests - Cancelled Waiter
    @Test
    func keepsOperationWhenFirstWaiterIsCancelled() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        firstWaiter.cancel()
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await firstWaiter.value }
        #expect(try await secondWaiter.value == 1)
    }

    @Test
    func keepsOperationWhenSecondWaiterIsCancelled() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        secondWaiter.cancel()
        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        await #expect(throws: CancellationError.self) { try await secondWaiter.value }
    }

    @Test
    func cancelledWaiterThrowsCancellationErrorWhenOperationFails() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        firstWaiter.cancel()
        operation.fail()

        await #expect(throws: CancellationError.self) { try await firstWaiter.value }
        await #expect(throws: HeldOperation.OperationError.self) { try await secondWaiter.value }
    }

    // MARK: Tests - Reset
    // The caller of a reset, such as a refresh, isn't waiting on the operation it resets
    @Test
    func resetKeepsOperationWithOneWaiter() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: false)
        operation.succeed()

        #expect(try await waiter.value == 1)
    }

    @Test
    func resetStartsNewOperationForLaterCallWhileKeptOneRuns() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: false)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await laterOperation.run(2) }
        }

        try await laterOperation.waitForCall(count: 1)

        laterOperation.succeed()
        operation.succeed()

        #expect(try await laterWaiter.value == 2)
        #expect(try await waiter.value == 1)
    }

    // A waiter of a kept operation leaving must not touch the operation that replaced it
    @Test
    func cancelledWaiterOfKeptOperationLeavesLaterOperationRunning() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: false)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await laterOperation.run(2) }
        }

        try await laterOperation.waitForCall(count: 1)

        waiter.cancel()
        laterOperation.succeed()
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await waiter.value }
        #expect(try await laterWaiter.value == 2)
        #expect(laterOperation.callCount == 1)
    }

    @Test
    func resetAllKeepsOperationsWithWaiters() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let firstWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run(key: 2) { try await operation.run(2) }
        }

        try await operation.waitForCall(count: 2)

        managedTask.resetAll(cancelForAllWaiters: false)
        #expect(managedTask.keys.isEmpty)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await laterOperation.run(3) }
        }

        try await laterOperation.waitForCall(count: 1)

        laterOperation.succeed()
        operation.succeed()

        #expect(try await laterWaiter.value == 3)
        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 2)
    }

    @Test
    func resetKeepsOperationWithSeveralWaiters() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        managedTask.reset(key: 1, cancelForAllWaiters: false)
        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 1)
    }

    @Test
    func resetForAllWaitersCancelsOperation() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        managedTask.reset(key: 1, cancelForAllWaiters: true)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await firstWaiter.value }
        await #expect(throws: CancellationError.self) { try await secondWaiter.value }
    }

    @Test
    func resetOperationThrowsCancellationErrorWhenItFails() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: true)
        operation.fail()

        await #expect(throws: CancellationError.self) { try await waiter.value }
    }

    @Test
    func resetAllCancelsOperationsForEveryKey() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let firstWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run(key: 2) { try await operation.run(2) }
        }

        try await operation.waitForCall(count: 2)

        managedTask.resetAll(cancelForAllWaiters: true)
        #expect(managedTask.keys.isEmpty)

        operation.succeed()

        await #expect(throws: CancellationError.self) { try await firstWaiter.value }
        await #expect(throws: CancellationError.self) { try await secondWaiter.value }
    }

    @Test
    func runsNewOperationAfterReset() async throws {
        let managedTask: KeyedManagedTask<Int, Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(key: 1, cancelForAllWaiters: true)
        #expect(try await managedTask.run(key: 1) { 2 } == 2)

        operation.succeed()

        await #expect(throws: CancellationError.self) { try await waiter.value }
    }

    // MARK: Helpers
    // Starts two waiters that share the operation, which returns `1`
    private static func startWaiters(
        managedTask: KeyedManagedTask<Int, Int>,
        operation: HeldOperation
    ) async throws -> (WaiterTask, WaiterTask) {
        let firstWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run(key: 1) { try await operation.run(2) }
        }

        await Task.settle()

        return (firstWaiter, secondWaiter)
    }

    // MARK: Types
    private typealias WaiterTask = Task<Int, any Error>
}
