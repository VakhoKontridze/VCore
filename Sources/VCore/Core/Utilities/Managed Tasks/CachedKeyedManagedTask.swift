//
//  CachedKeyedManagedTask.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/5/26.
//

import Foundation
import os

/// `Task` wrapper that caches and deduplicates concurrent calls per key, ensuring only one operation per key runs at a time.
nonisolated public final class CachedKeyedManagedTask<Key, Success>: Sendable
    where
        Key: Hashable & Sendable,
        Success: Sendable
{
    // MARK: Properties
    private let task: KeyedManagedTask<Key, Success> = .init()

    private let lock: OSAllocatedUnfairLock<State> = .init(initialState: State())

    // MARK: Initializers
    /// Initializes `CachedKeyedManagedTask`.
    public init() {}

    // MARK: Operations
    /// Cached values.
    public var values: [Key: Success] { lock.withLock { $0.entries } }

    /// Cached value for the given key.
    public func value(key: Key) -> Success? {
        lock.withLock { $0.entries[key] }
    }

    /// Reads from cache, runs the operation for the given key, or joins an existing in-flight operation for that key if one exists.
    /// If the caller is cancelled, it detaches without affecting other waiters, and throws `CancellationError`, even if the operation fails.
    public func run(
        key: Key,
        @_implicitSelfCapture operation: @Sendable @escaping () async throws -> Success
    ) async throws -> Success {
        let (cachedSuccess, generation): (Success?, Generation) = lock.withLock { state in
            (state.entries[key], state.generations(key: key))
        }

        if let cachedSuccess {
            return cachedSuccess
        }

        let success: Success = try await task.run(key: key, operation: operation)
        try Task.checkCancellation()

        lock.withLock { state in
            // Writes only if empty, as another wait may have already arrived here,
            // and only if no reset came since, as the value may predate it
            if
                state.entries[key] == nil,
                state.generations(key: key) == generation
            {
                state.entries[key] = success
            }
        }

        return success
    }

    /// Caches a value for the given key obtained outside `run(key:operation:)`, such as one returned by a write.
    ///
    /// Writes only if empty, as `run(key:operation:)` does. To overwrite a cached value, call `reset(key:cancelForAllWaiters:clearCache:)` first.
    public func seed(key: Key, value: Success) {
        lock.withLock { state in
            if state.entries[key] == nil {
                state.entries[key] = value
            }
        }
    }

    /// Resets operation for the given key.
    ///
    /// A later call starts a new operation.
    ///
    /// If `cancelForAllWaiters` is `true`, operation will be cancelled, and callers already waiting throw `CancellationError`.
    /// If `cancelForAllWaiters` is `false`, operation will only be cancelled if no callers are waiting. Otherwise, it runs to its end for the callers already waiting, even if they all leave, and keeps any side effects of its own, while its value is never cached.
    ///
    /// The caller of a reset is never counted as a waiter, so a reset before a refresh never cancels another caller's operation.
    public func reset(
        key: Key,
        cancelForAllWaiters: Bool,
        clearCache: Bool
    ) {
        // Detaches first, so a run that reads the new generation can only start or join a later operation
        task.reset(key: key, cancelForAllWaiters: cancelForAllWaiters)

        lock.withLock { state in
            state.keyGenerations[key, default: 0] += 1

            if clearCache {
                state.entries[key] = nil
            }
        }
    }

    /// Resets all operations across all keys.
    ///
    /// Later calls start new operations.
    ///
    /// If `cancelForAllWaiters` is `true`, all operations will be cancelled, and callers already waiting throw `CancellationError`.
    /// If `cancelForAllWaiters` is `false`, only operations with no callers waiting will be cancelled. The others run to their end for the callers already waiting, even if they all leave, and keep any side effects of their own, while their values are never cached.
    ///
    /// The caller of a reset is never counted as a waiter, so a reset before a refresh never cancels another caller's operation.
    public func resetAll(cancelForAllWaiters: Bool, clearCache: Bool) {
        // Detaches first, so a run that reads the new generation can only start or join a later operation
        task.resetAll(cancelForAllWaiters: cancelForAllWaiters)

        lock.withLock { state in
            state.generation += 1
            state.keyGenerations.removeAll() // A run from before still differs in `all`

            if clearCache {
                state.entries.removeAll()
            }
        }
    }

    // MARK: Types
    private typealias Generation = (all: Int, key: Int)

    nonisolated private struct State {
        // MARK: Properties
        var entries: [Key: Success] = [:]

        var generation: Int = 0 // Advanced by every reset of all keys
        var keyGenerations: [Key: Int] = [:] // Advanced by every reset of one key

        // MARK: Helpers
        func generations(key: Key) -> Generation {
            (generation, keyGenerations[key] ?? 0)
        }
    }
}
