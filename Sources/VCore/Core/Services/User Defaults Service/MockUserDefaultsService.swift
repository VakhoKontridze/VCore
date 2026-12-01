//
//  MockUserDefaultsService.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 28/5/26.
//

public import Foundation
import os

/// Object that performs get, set, and delete `UserDefaults` operations.
nonisolated open class MockUserDefaultsService: UserDefaultsService, @unchecked Sendable {
    // MARK: Properties - Lock
    private let lock: OSAllocatedUnfairLock<State> = .init(uncheckedState: State()) // Unchecked, as `State.storage` holds `Any`

    // MARK: Properties - JSON Encoder
    /// `JSONEncoder`.
    ///
    /// Used in `Codable` methods.
    open var jsonEncoder: JSONEncoder {
        get { lock.withLockUnchecked { $0.jsonEncoder } }
        set { lock.withLockUnchecked { $0.jsonEncoder = newValue } }
    }

    // MARK: Properties - JSON Decoder
    /// `JSONDecoder`.
    ///
    /// Used in `Codable` methods.
    open var jsonDecoder: JSONDecoder {
        get { lock.withLockUnchecked { $0.jsonDecoder } }
        set { lock.withLockUnchecked { $0.jsonDecoder = newValue } }
    }

    // MARK: Initializers
    /// Initializes `MockUserDefaultsService`.
    public init() {}

    // MARK: Operations
    /// Returns object associated with the key.
    open func get<Value>(
        key: String
    ) throws -> Value {
        try lock.withLockUnchecked { state in
            try storedValue(
                state: state,
                key: key
            )
        }
    }

    /// Sets object with the key.
    open func set<Value>(
        key: String,
        value: Value
    ) {
        lock.withLockUnchecked { state in
            state.storage[key] = value
        }
    }

    /// Deletes object associated with the key.
    open func delete(
        key: String
    ) {
        _ = lock.withLockUnchecked { state in
            state.storage.removeValue(forKey: key)
        }
    }

    // MARK: Operations - Raw Representable
    /// Returns `RawRepresentable` associated with the key.
    open func getRawRepresentable<Value>(
        key: String
    ) throws -> Value
        where Value: RawRepresentable
    {
        try lock.withLockUnchecked { state in
            let rawValue: Value.RawValue = try storedValue(
                state: state,
                key: key
            )

            guard
                let value: Value = .init(rawValue: rawValue)
            else {
                throw UserDefaultsServiceError.failedToGet
            }

            return value
        }
    }

    /// Sets `RawRepresentable` with the key.
    open func setRawRepresentable<Value>(
        key: String,
        value: Value
    )
        where Value: RawRepresentable
    {
        set(
            key: key,
            value: value.rawValue
        )
    }

    /// Deletes `RawRepresentable` associated with the key.
    open func deleteRawRepresentable(
        key: String
    ) {
        delete(
            key: key
        )
    }

    // MARK: Operations - Codable
    /// Returns `Codable` associated with the key.
    open func getCodable<Value>(
        key: String
    ) throws -> Value
        where Value: Decodable
    {
        try lock.withLockUnchecked { state in
            let data: Data = try storedValue(
                state: state,
                key: key
            )

            let value: Value
            do {
                value = try state.jsonDecoder.decode(from: data)

            } catch {
                throw UserDefaultsServiceError.failedToGet
            }

            return value
        }
    }

    /// Sets `Codable` with the key.
    open func setCodable<Value>(
        key: String,
        value: Value
    ) throws
        where Value: Encodable
    {
        try lock.withLockUnchecked { state in
            let data: Data
            do {
                data = try state.jsonEncoder.encode(value)

            } catch {
                throw UserDefaultsServiceError.failedToSet
            }

            state.storage[key] = data
        }
    }

    /// Deletes `Codable` associated with the key.
    open func deleteCodable(
        key: String
    ) {
        delete(
            key: key
        )
    }

    // MARK: Helpers
    private func storedValue<Value>(
        state: State,
        key: String
    ) throws -> Value {
        guard
            let valueAny: Any = state.storage[key]
        else {
            throw UserDefaultsServiceError.failedToGet
        }

        guard
            let value: Value = valueAny as? Value
        else {
            throw CastingError(from: "\(type(of: valueAny))", to: "\(Value.self)")
        }

        return value
    }

    // MARK: Types
    nonisolated private struct State {
        var storage: [String: Any] = [:]
        var jsonEncoder: JSONEncoder = .init()
        var jsonDecoder: JSONDecoder = .init()
    }
}
