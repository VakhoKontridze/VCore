//
//  HeldOperation.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import os
@testable import VCore

// Holds each call until `succeed()` or `fail()`, and ignores cancellation meanwhile.
// A call that arrives after either ends the same way at once.
nonisolated final class HeldOperation: Sendable {
    // MARK: Properties
    private let state: OSAllocatedUnfairLock<State> = .init(initialState: State())

    var callCount: Int { state.withLock { $0.callCount } }

    // MARK: Operations
    func run(_ value: Int) async throws -> Int {
        await withCheckedContinuation { continuation in
            let isReleased: Bool = state.withLock { state in
                state.callCount += 1

                if state.result == nil {
                    state.heldContinuations.append(continuation)
                }

                return state.result != nil
            }

            if isReleased {
                continuation.resume()
            }
        }

        if case .failure(let error) = state.withLock({ $0.result }) {
            throw error
        }

        return value
    }

    func waitForCall(count: Int) async throws {
        let deadline: ContinuousClock.Instant = .now + .seconds(10)

        while ContinuousClock.now < deadline {
            if callCount >= count { return }
            await Task.yield()
        }

        throw TimeoutError()
    }

    func succeed() {
        release(result: .success(()))
    }

    func fail() {
        release(result: .failure(OperationError()))
    }

    private func release(result: Result<Void, OperationError>) {
        let continuations: [CheckedContinuation<Void, Never>] = state.withLock { state in
            defer { state.heldContinuations = [] }

            state.result = result

            return state.heldContinuations
        }

        for continuation in continuations {
            continuation.resume()
        }
    }

    // MARK: Types
    nonisolated struct OperationError: BaseErrorProtocol {
        static let domain: String = "com.vakhtang-kontridze.vcore.tests.held-operation"
        let code: Int = 1
        var description: String { "Operation failed" }
    }

    nonisolated struct TimeoutError: BaseErrorProtocol {
        static let domain: String = "com.vakhtang-kontridze.vcore.tests.held-operation-timeout"
        let code: Int = 1
        var description: String { "The call never arrived" }
    }

    nonisolated private struct State {
        var callCount: Int = 0
        var heldContinuations: [CheckedContinuation<Void, Never>] = []
        var result: Result<Void, OperationError>?
    }
}
