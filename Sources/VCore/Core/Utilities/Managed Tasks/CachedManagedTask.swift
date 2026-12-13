//
//  CachedManagedTask.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/5/26.
//

import Foundation
import os

/// `Task` wrapper that caches and deduplicates concurrent calls, ensuring only one operation runs at a time.
nonisolated public final class CachedManagedTask<Success>: Sendable where Success: Sendable {
    // MARK: Properties
    private let task: ManagedTask<Success> = .init()

    private let lock: OSAllocatedUnfairLock<State> = .init(initialState: State())

    // MARK: Initializers
    /// Initializes `CachedManagedTask`.
    public init() {}

    // MARK: Operations
    /// Value.
    public var value: Success? { lock.withLock { $0.value } }

    /// Reads from cache, runs the operation, or joins an existing in-flight operation if one exists.
    /// If the caller is cancelled, it detaches without affecting other waiters, and throws `CancellationError`, even if the operation fails.
    public func run(
        @_implicitSelfCapture operation: @Sendable @escaping () async throws -> Success
    ) async throws -> Success {
        let (cachedSuccess, generation): (Success?, Int) = lock.withLock { state in
            (state.value, state.generation)
        }

        if let cachedSuccess {
            return cachedSuccess
        }

        let success: Success = try await task.run(operation: operation)
        try Task.checkCancellation()

        lock.withLock { state in
            // Writes only if empty, as another wait may have already arrived here,
            // and only if no reset came since, as the value may predate it
            if
                state.value == nil,
                state.generation == generation
            {
                state.value = success
            }
        }

        return success
    }

    /// Caches a value obtained outside `run(operation:)`, such as one returned by a write.
    ///
    /// Writes only if empty, as `run(operation:)` does. To overwrite a cached value, call `reset(cancelForAllWaiters:clearCache:)` first.
    public func seed(value: Success) {
        lock.withLock { state in
            if state.value == nil {
                state.value = value
            }
        }
    }

    /// Resets operation.
    ///
    /// A later call starts a new operation.
    ///
    /// If `cancelForAllWaiters` is `true`, operation will be cancelled, and callers already waiting throw `CancellationError`.
    /// If `cancelForAllWaiters` is `false`, operation will only be cancelled if no callers are waiting. Otherwise, it runs to its end for the callers already waiting, even if they all leave, and keeps any side effects of its own, while its value is never cached.
    ///
    /// The caller of a reset is never counted as a waiter, so a reset before a refresh never cancels another caller's operation.
    public func reset(cancelForAllWaiters: Bool, clearCache: Bool) {
        // Detaches first, so a run that reads the new generation can only start or join a later operation
        task.reset(cancelForAllWaiters: cancelForAllWaiters)

        lock.withLock { state in
            state.generation += 1

            if clearCache {
                state.value = nil
            }
        }
    }

    // MARK: Types
    nonisolated private struct State {
        var value: Success?
        var generation: Int = 0 // Advanced by every reset
    }
}
