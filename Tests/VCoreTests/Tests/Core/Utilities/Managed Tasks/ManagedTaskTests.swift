//
//  ManagedTaskTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/3/26.
//

import Foundation
import Testing
@testable import VCore

struct ManagedTaskTests {
    // MARK: Tests - Deduplication
    @Test
    func runsSequentialCallsIndependently() async throws {
        let managedTask: ManagedTask<Int> = .init()

        #expect(try await managedTask.run { 1 } == 1)
        #expect(try await managedTask.run { 2 } == 2)
    }

    @Test
    func sharesOneOperationBetweenConcurrentCalls() async throws {
        let managedTask: ManagedTask<Int> = .init()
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
    func passesOperationErrorToEveryWaiter() async throws {
        let managedTask: ManagedTask<Int> = .init()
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
        let managedTask: ManagedTask<Int> = .init()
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
        let managedTask: ManagedTask<Int> = .init()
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
        let managedTask: ManagedTask<Int> = .init()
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
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: false)
        operation.succeed()

        #expect(try await waiter.value == 1)
    }

    @Test
    func resetStartsNewOperationForLaterCallWhileKeptOneRuns() async throws {
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: false)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run { try await laterOperation.run(2) }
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
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: false)

        let laterOperation: HeldOperation = .init()
        let laterWaiter: WaiterTask = .init {
            try await managedTask.run { try await laterOperation.run(2) }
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
    func resetKeepsOperationWithSeveralWaiters() async throws {
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        managedTask.reset(cancelForAllWaiters: false)
        operation.succeed()

        #expect(try await firstWaiter.value == 1)
        #expect(try await secondWaiter.value == 1)
    }

    @Test
    func resetForAllWaitersCancelsOperation() async throws {
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let (firstWaiter, secondWaiter): (WaiterTask, WaiterTask) = try await Self.startWaiters(
            managedTask: managedTask,
            operation: operation
        )

        managedTask.reset(cancelForAllWaiters: true)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await firstWaiter.value }
        await #expect(throws: CancellationError.self) { try await secondWaiter.value }
    }

    @Test
    func resetOperationThrowsCancellationErrorWhenItFails() async throws {
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: true)
        operation.fail()

        await #expect(throws: CancellationError.self) { try await waiter.value }
    }

    @Test
    func runsNewOperationAfterReset() async throws {
        let managedTask: ManagedTask<Int> = .init()
        let operation: HeldOperation = .init()

        let waiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        managedTask.reset(cancelForAllWaiters: true)
        #expect(try await managedTask.run { 2 } == 2)

        operation.succeed()

        await #expect(throws: CancellationError.self) { try await waiter.value }
    }

    // MARK: Helpers
    // Starts two waiters that share the operation, which returns `1`
    private static func startWaiters(
        managedTask: ManagedTask<Int>,
        operation: HeldOperation
    ) async throws -> (WaiterTask, WaiterTask) {
        let firstWaiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(1) }
        }

        try await operation.waitForCall(count: 1)

        let secondWaiter: WaiterTask = .init {
            try await managedTask.run { try await operation.run(2) }
        }

        await Task.settle()

        return (firstWaiter, secondWaiter)
    }

    // MARK: Types
    private typealias WaiterTask = Task<Int, any Error>
}
