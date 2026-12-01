//
//  DefaultUserDefaultsService.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 08.09.24.
//

public import Foundation
import OSLog

/// Object that performs get, set, and delete `UserDefaults` operations.
nonisolated open class DefaultUserDefaultsService: UserDefaultsService, @unchecked Sendable {
    // MARK: Properties - Singleton
    /// Shared instance of `DefaultUserDefaultsService`.
    public static let shared: DefaultUserDefaultsService = .init(userDefaults: .standard)

    // MARK: Properties - UserDefaults
    /// `UserDefaults` store.
    open var userDefaults: UserDefaults {
        get { lock.withLockUnchecked { $0.userDefaults } }
        set { lock.withLockUnchecked { $0.userDefaults = newValue } }
    }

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

    // MARK: Properties - Lock
    private let lock: OSAllocatedUnfairLock<State>

    // MARK: Initializers
    /// Initializes `DefaultUserDefaultsService` with `UserDefaults`.
    public init(
        userDefaults: UserDefaults
    ) {
        self.lock = .init(uncheckedState: State(userDefaults: userDefaults)) // Unchecked, as `UserDefaults` isn't `Sendable`
    }

    // MARK: Operations
    /// Returns object associated with the key.
    open func get<Value>(
        key: String
    ) throws -> Value {
        guard
            let valueAny: Any = userDefaults.object(forKey: key)
        else {
            throw UserDefaultsServiceError.failedToGet // Error shouldn't be logged if data simply isn't there
        }

        guard
            let value: Value = valueAny as? Value
        else {
            let fromType: any Any.Type = type(of: valueAny)
            Logger.default.error("Failed to cast '\(fromType)' to '\(Value.self)' in 'DefaultUserDefaultsService.get(key:)'")

            throw CastingError(
                from: "\(fromType)",
                to: "\(Value.self)"
            )
        }

        return value
    }

    /// Sets object with the key.
    open func set<Value>(
        key: String,
        value: Value
    ) {
        userDefaults.set(value, forKey: key)
    }

    /// Deletes object associated with the key.
    open func delete(
        key: String
    ) {
        userDefaults.removeObject(forKey: key)
    }

    // MARK: Operations - Raw Representable
    /// Returns `RawRepresentable` associated with the key.
    open func getRawRepresentable<Value>(
        key: String
    ) throws -> Value
        where Value: RawRepresentable
    {
        let rawValue: Value.RawValue = try get(key: key)

        guard
            let value: Value = .init(rawValue: rawValue)
        else {
            Logger.default.error("Failed to initialize '\(Value.self)' with 'rawValue' '\(String(describing: rawValue))' in 'DefaultUserDefaultsService.getRawRepresentable(key:)'")
            throw UserDefaultsServiceError.failedToGet
        }

        return value
    }

    /// Sets `RawRepresentable` with the key.
    open func setRawRepresentable<Value>(
        key: String,
        value: Value
    )
        where Value: RawRepresentable
    {
        set(key: key, value: value.rawValue)
    }

    /// Deletes `RawRepresentable` associated with the key.
    open func deleteRawRepresentable(
        key: String
    ) {
        delete(key: key)
    }

    // MARK: Operations - Codable
    /// Returns `Codable` associated with the key.
    open func getCodable<Value>(
        key: String
    ) throws -> Value
        where Value: Decodable
    {
        let data: Data = try get(key: key)

        let value: Value
        do {
            value = try jsonDecoder.decode(from: data)

        } catch {
            Logger.default.error("Failed to decode '\(Value.self)' from 'Data' in 'DefaultUserDefaultsService.getCodable(key:)': \(String(reflecting: error))")
            throw UserDefaultsServiceError.failedToGet
        }

        return value
    }

    /// Sets `Codable` with the key.
    open func setCodable<Value>(
        key: String,
        value: Value
    ) throws
        where Value: Encodable
    {
        let data: Data
        do {
            data = try jsonEncoder.encode(value)

        } catch {
            Logger.default.error("Failed to encode '\(Value.self)' to 'Data' in 'DefaultUserDefaultsService.setCodable(key:value:)': \(String(reflecting: error))")
            throw UserDefaultsServiceError.failedToSet
        }

        set(key: key, value: data)
    }

    /// Deletes `Codable` associated with the key.
    open func deleteCodable(
        key: String
    ) {
        delete(key: key)
    }

    // MARK: Types
    nonisolated private struct State {
        var userDefaults: UserDefaults
        var jsonEncoder: JSONEncoder = .init()
        var jsonDecoder: JSONDecoder = .init()
    }
}
