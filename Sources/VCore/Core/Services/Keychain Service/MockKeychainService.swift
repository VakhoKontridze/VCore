//
//  MockKeychainService.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 28/5/26.
//

public import Foundation
import os

/// Object that performs get, set, and delete Keychain operations.
nonisolated open class MockKeychainService: KeychainService, @unchecked Sendable {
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
    /// Initializes `MockKeychainService`.
    public init() {}

    // MARK: Operations
    /// Returns `Data` associated with the key.
    open func getData(
        key: String
    ) throws -> Data {
        try lock.withLockUnchecked { state in
            try storedData(
                state: state,
                key: key
            )
        }
    }

    /// Sets `Data` with the key.
    open func setData(
        key: String,
        value: Data
    ) throws {
        lock.withLockUnchecked { state in
            state.storage[key] = value
        }
    }

    /// Deletes `Data` associated with the key.
    open func deleteData(
        key: String
    ) throws {
        _ = lock.withLockUnchecked { state in
            state.storage.removeValue(forKey: key)
        }
    }

    // MARK: Operations
    /// Returns `Codable` associated with the key.
    open func getCodable<Value>(
        key: String
    ) throws -> Value
        where Value: Decodable
    {
        try lock.withLockUnchecked { state in
            let data: Data = try storedData(
                state: state,
                key: key
            )

            let value: Value
            do {
                value = try state.jsonDecoder.decode(from: data)

            } catch {
                throw KeychainServiceError.failedToGet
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
                throw KeychainServiceError.failedToSet
            }

            state.storage[key] = data
        }
    }

    /// Deletes `Codable` associated with the key.
    open func deleteCodable(
        key: String
    ) throws {
        try deleteData(
            key: key
        )
    }

    // MARK: Subscript
    open subscript(
        key: String
    ) -> Data? {
        get {
            try? getData(key: key)
        }
        set {
            if let newValue {
                try? setData(key: key, value: newValue)
            } else {
                try? deleteData(key: key)
            }
        }
    }

    // MARK: Helpers
    private func storedData(
        state: State,
        key: String
    ) throws -> Data {
        guard
            let valueAny: Any = state.storage[key]
        else {
            throw KeychainServiceError.failedToGet
        }

        guard
            let data: Data = valueAny as? Data
        else {
            throw CastingError(from: "\(type(of: valueAny))", to: "Data")
        }

        return data
    }

    // MARK: Types
    nonisolated private struct State {
        var storage: [String: Any] = [:]
        var jsonEncoder: JSONEncoder = .init()
        var jsonDecoder: JSONDecoder = .init()
    }
}
