//
//  LockedAtomicNumber.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 04.07.23.
//

import Foundation
import os

/// Thread-safe, automatically incremented `Number`.
///
///     let idGenerator: LockedAtomicNumber<Int> = .init()
///
///     func generateID() -> Int {
///         idGenerator.getAndIncrement()
///     }
///
nonisolated public final class LockedAtomicNumber<Number>: @unchecked Sendable where Number: SignedNumeric {
    // MARK: Properties
    private let lock: OSAllocatedUnfairLock<State>

    // MARK: Initializers
    /// Initializes `LockedAtomicNumber` with an initial value.
    public init(
        value: Number = .zero // `zero` used instead of `0` to avoid automatically inferring `Int`
    ) {
        self.lock = OSAllocatedUnfairLock(uncheckedState: State(value: value)) // Unchecked, as `Number` isn't `Sendable`
    }

    // MARK: Reading
    /// Gets current value.
    public func get() -> Number {
        lock.withLockUnchecked { $0.value }
    }

    // MARK: Mutating
    /// Modifies current value.
    public func modify(
        _ modify: (Number) -> Number
    ) {
        lock.withLockUnchecked { state in
            state.value = modify(state.value)
        }
    }

    /// Sets current value to a given value.
    public func set(
        _ newValue: Number
    ) {
        modify { _ in newValue }
    }

    /// Adds a given value to current value.
    public func add(
        _ valueToAdd: Number
    ) {
        modify { $0 + valueToAdd }
    }

    /// Adds `1` to current value.
    public func increment() {
        add(1)
    }

    /// Adds `-1` to current value.
    public func decrement() {
        add(-1)
    }

    // MARK: Mutating and Reading
    /// Modifies current value, and returns it.
    public func modifyAndGet(
        _ modify: (Number) -> Number
    ) -> Number {
        lock.withLockUnchecked { state in
            state.value = modify(state.value)
            return state.value
        }
    }

    /// Sets current value to a given value, and returns it.
    public func setAndGet(
        _ newValue: Number
    ) -> Number {
        modifyAndGet { _ in newValue }
    }

    /// Adds a given value to current value, and returns it.
    public func addAndGet(
        _ valueToAdd: Number
    ) -> Number {
        modifyAndGet { $0 + valueToAdd }
    }

    /// Adds `1` to current value, and returns it.
    public func incrementAndGet() -> Number {
        addAndGet(1)
    }

    /// Adds `-1` to current value, and returns it.
    public func decrementAndGet() -> Number {
        addAndGet(-1)
    }

    // MARK: Reading and Mutating
    /// Returns current value, and modifies it.
    public func getAndModify(
        _ modify: (Number) -> Number
    ) -> Number {
        lock.withLockUnchecked { state in
            let currentValue: Number = state.value
            state.value = modify(state.value)
            return currentValue
        }
    }

    /// Returns current value, and sets it to a given value.
    public func getAndSet(
        _ newValue: Number
    ) -> Number {
        getAndModify { _ in newValue }
    }

    /// Returns current value, and adds a given value to it.
    public func getAndAdd(
        _ valueToAdd: Number
    ) -> Number {
        getAndModify { $0 + valueToAdd }
    }

    /// Returns current value, and adds `1` to it.
    public func getAndIncrement() -> Number {
        getAndAdd(1)
    }

    /// Returns current value, and adds `-1` to it.
    public func getAndDecrement() -> Number {
        getAndAdd(-1)
    }

    // MARK: Types
    nonisolated private struct State {
        var value: Number
    }
}
