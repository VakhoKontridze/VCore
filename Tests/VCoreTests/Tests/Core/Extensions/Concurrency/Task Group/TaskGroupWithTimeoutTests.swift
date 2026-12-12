//
//  TaskGroupWithTimeoutTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import os
import Testing
@testable import VCore

struct TaskGroupWithTimeoutTests {
    // MARK: Tests
    @Test
    func returnsOperationValueWhenItFinishesFirst() async throws {
        let output: Int = try await withTimeout(timeout: .seconds(3_600)) { 42 }

        #expect(output == 42)
    }

    @Test
    func throwsTimeoutWhenOperationNeverFinishes() async {
        await #expect(throws: WithTimeoutError.timeout) {
            try await withTimeout(of: Int.self, timeout: .milliseconds(1)) {
                try await Task.suspendUntilCancelled()

                return 1
            }
        }
    }

    @Test
    func throwsGivenTimeoutError() async {
        await #expect(throws: MessageError("Custom")) {
            try await withTimeout(
                of: Int.self,
                timeout: .milliseconds(1),
                timeoutError: MessageError("Custom")
            ) {
                try await Task.suspendUntilCancelled()

                return 1
            }
        }
    }

    @Test
    func cancelsOperationWhenTimeoutWins() async {
        let isOperationCancelled: OSAllocatedUnfairLock<Bool> = .init(initialState: false)

        _ = try? await withTimeout(of: Int.self, timeout: .milliseconds(1)) {
            defer { isOperationCancelled.withLock { $0 = Task.isCancelled } }

            try await Task.suspendUntilCancelled()

            return 1
        }

        #expect(isOperationCancelled.withLock { $0 })
    }

    @Test
    func throwsCancellationErrorWhenURLSessionRequestIsCancelled() async {
        await #expect(throws: CancellationError.self) {
            try await withTimeout(of: Int.self, timeout: .seconds(3_600)) {
                throw URLError(.cancelled)
            }
        }
    }

    @Test
    func throwsOperationErrorWhenItFailsFirst() async {
        let operation: HeldOperation = .init()
        operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await withTimeout(timeout: .seconds(3_600)) { try await operation.run(1) }
        }
    }
}
