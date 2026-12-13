//
//  ManagedTask.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/3/26.
//

import Foundation
import os

/// `Task` wrapper that deduplicates concurrent calls, ensuring only one operation runs at a time.
nonisolated public final class ManagedTask<Success>: Sendable where Success: Sendable {
    // MARK: Properties
    private let lock: OSAllocatedUnfairLock<State> = .init(initialState: State())

    // MARK: Initializers
    /// Initializes `ManagedTask`.
    public init() {}

    // MARK: Operations
    /// Runs the operation, or joins an existing in-flight operation if one exists.
    /// If the caller is cancelled, it detaches without affecting other waiters, and throws `CancellationError`, even if the operation fails.
    public func run(
        @_implicitSelfCapture operation: @Sendable @escaping () async throws -> Success
    ) async throws -> Success {
        let (sessionID, task): (Int, TaskType) = lock.withLock { state in
            if let existingTask: TaskType = state.task {
                state.waiterCount += 1

                return (state.sessionID, existingTask)

            } else {
                state.sessionID += 1
                let sessionID: Int = state.sessionID

                state.waiterCount = 1

                let task: TaskType = .init {
                    defer {
                        lock.withLock { state in
                            if sessionID == state.sessionID {
                                state.task = nil
                            }
                        }
                    }

                    let success: Success
                    do {
                        success = try await operation()
                        try Task.checkCancellation()

                    } catch let error as URLError where error.code == .cancelled {
                        throw CancellationError() // URLSession's cancellation, from an `operation` that bypasses the network layer

                    } catch {
                        try Task.checkCancellation() // A reset cancels `operation`, which may still fail with an error of its own

                        throw error
                    }

                    return success
                }

                state.task = task

                return (sessionID, task)
            }
        }

        // `max` guards against a double decrement if both `operation`'s defer and `onCancel` fire for the same waiter
        return try await withTaskCancellationHandler(
            operation: {
                defer {
                    lock.withLock { state in
                        if sessionID == state.sessionID {
                            state.waiterCount = max(0, state.waiterCount - 1)
                        }
                    }
                }

                let success: Success
                do {
                    success = try await task.value

                } catch {
                    try Task.checkCancellation() // A cancelled waiter detaches, while the shared `operation` may fail with an error of its own

                    throw error
                }

                try Task.checkCancellation()

                return success
            },
            onCancel: {
                let taskToCancel: TaskType? = lock.withLock { state in
                    guard sessionID == state.sessionID else { return nil }

                    state.waiterCount = max(0, state.waiterCount - 1)
                    guard state.waiterCount == 0 else { return nil }

                    let task: TaskType? = state.task
                    state.sessionID += 1
                    state.task = nil

                    return task
                }

                taskToCancel?.cancel()
            }
        )
    }

    /// Resets operation.
    ///
    /// A later call starts a new operation.
    ///
    /// If `cancelForAllWaiters` is `true`, operation will be cancelled, and callers already waiting throw `CancellationError`.
    /// If `cancelForAllWaiters` is `false`, operation will only be cancelled if no callers are waiting. Otherwise, it runs to its end for the callers already waiting, even if they all leave, and keeps any side effects of its own.
    ///
    /// The caller of a reset is never counted as a waiter, so a reset before a refresh never cancels another caller's operation.
    public func reset(cancelForAllWaiters: Bool) {
        let taskToCancel: TaskType? = lock.withLock { state in
            let task: TaskType? = state.task
            let waiterCount: Int = state.waiterCount

            state.sessionID += 1
            state.task = nil
            state.waiterCount = 0

            guard
                cancelForAllWaiters ||
                waiterCount == 0
            else {
                return nil
            }

            return task
        }

        taskToCancel?.cancel()
    }

    // MARK: Types
    private typealias TaskType = Task<Success, any Error>

    nonisolated private struct State {
        var sessionID: Int = 0
        var task: TaskType?
        var waiterCount: Int = 0
    }
}
