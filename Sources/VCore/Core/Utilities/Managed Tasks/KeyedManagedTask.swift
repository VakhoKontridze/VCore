//
//  KeyedManagedTask.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/3/26.
//

import Foundation
import os

/// `Task` wrapper that deduplicates concurrent calls per key, ensuring only one operation per key runs at a time.
nonisolated public final class KeyedManagedTask<Key, Success>: Sendable
    where
        Key: Hashable & Sendable,
        Success: Sendable
{
    // MARK: Properties
    private let lock: OSAllocatedUnfairLock<State> = .init(initialState: State())

    // MARK: Initializers
    /// Initializes `KeyedManagedTask`.
    public init() {}

    // MARK: Operations
    /// Keys with an operation a new call would join.
    public var keys: [Key] { lock.withLock { Array($0.entries.keys) } }

    /// Runs the operation for the given key, or joins an existing in-flight operation for that key if one exists.
    /// If the caller is cancelled, it detaches without affecting other waiters, and throws `CancellationError`, even if the operation fails.
    public func run(
        key: Key,
        @_implicitSelfCapture operation: @Sendable @escaping () async throws -> Success
    ) async throws -> Success {
        let (sessionID, task): (Int, TaskType) = lock.withLock { state in
            var entry: Entry = state.entries[key] ?? Entry()

            if let existingTask: TaskType = entry.task {
                entry.waiterCount += 1
                state.entries[key] = entry

                return (entry.sessionID, existingTask)

            } else {
                state.sessionID += 1
                let sessionID: Int = state.sessionID

                entry.sessionID = sessionID

                entry.waiterCount = 1

                let task: TaskType = .init {
                    defer {
                        lock.withLock { state in
                            if state.entries[key]?.sessionID == sessionID {
                                state.entries[key] = nil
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

                entry.task = task
                state.entries[key] = entry

                return (sessionID, task)
            }
        }

        // `max` guards against a double decrement if both `operation`'s defer and `onCancel` fire for the same waiter
        return try await withTaskCancellationHandler(
            operation: {
                defer {
                    lock.withLock { state in
                        if state.entries[key]?.sessionID == sessionID {
                            let count: Int = state.entries[key]?.waiterCount ?? 0
                            state.entries[key]?.waiterCount = max(0, count - 1)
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
                    guard sessionID == state.entries[key]?.sessionID else { return nil }

                    let count: Int = state.entries[key]?.waiterCount ?? 0
                    state.entries[key]?.waiterCount = max(0, count - 1)
                    guard (state.entries[key]?.waiterCount ?? 0) == 0 else { return nil }

                    let task: TaskType? = state.entries[key]?.task
                    state.entries[key] = nil

                    return task
                }

                taskToCancel?.cancel()
            }
        )
    }

    /// Resets operation for the given key.
    ///
    /// A later call starts a new operation.
    ///
    /// If `cancelForAllWaiters` is `true`, operation will be cancelled, and callers already waiting throw `CancellationError`.
    /// If `cancelForAllWaiters` is `false`, operation will only be cancelled if no callers are waiting. Otherwise, it runs to its end for the callers already waiting, even if they all leave, and keeps any side effects of its own.
    ///
    /// The caller of a reset is never counted as a waiter, so a reset before a refresh never cancels another caller's operation.
    public func reset(key: Key, cancelForAllWaiters: Bool) {
        let taskToCancel: TaskType? = lock.withLock { state in
            let entry: Entry? = state.entries[key]
            state.entries[key] = nil

            guard
                cancelForAllWaiters ||
                (entry?.waiterCount ?? 0) == 0
            else {
                return nil
            }

            return entry?.task
        }

        taskToCancel?.cancel()
    }

    /// Resets all operations across all keys.
    ///
    /// Later calls start new operations.
    ///
    /// If `cancelForAllWaiters` is `true`, all operations will be cancelled, and callers already waiting throw `CancellationError`.
    /// If `cancelForAllWaiters` is `false`, only operations with no callers waiting will be cancelled. The others run to their end for the callers already waiting, even if they all leave, and keep any side effects of their own.
    ///
    /// The caller of a reset is never counted as a waiter, so a reset before a refresh never cancels another caller's operation.
    public func resetAll(cancelForAllWaiters: Bool) {
        let tasksToCancel: [TaskType] = lock.withLock { state in
            let entries: [Entry] = Array(state.entries.values)
            state.entries.removeAll()

            return entries.compactMap { entry in
                guard
                    cancelForAllWaiters ||
                    entry.waiterCount == 0
                else {
                    return nil
                }

                return entry.task
            }
        }

        for task in tasksToCancel {
            task.cancel()
        }
    }

    // MARK: Types
    private typealias TaskType = Task<Success, any Error>

    nonisolated private struct Entry {
        var sessionID: Int = 0
        var task: TaskType?
        var waiterCount: Int = 0
    }

    nonisolated private struct State {
        var sessionID: Int = 0
        var entries: [Key: Entry] = [:]
    }
}
