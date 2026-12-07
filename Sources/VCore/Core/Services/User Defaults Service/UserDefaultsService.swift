//
//  UserDefaultsService.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 28/5/26.
//

import Foundation

/// Object that performs get, set, and delete `UserDefaults` operations.
nonisolated public protocol UserDefaultsService: AnyObject, Sendable {
    // MARK: Operations
    /// Returns object associated with the key.
    func get<Value>(key: String) throws -> Value

    /// Sets object with the key.
    func set<Value>(key: String, value: Value)

    /// Deletes object associated with the key.
    func delete(key: String)

    // MARK: Operations - Raw Representable
    /// Returns `RawRepresentable` associated with the key.
    func getRawRepresentable<Value>(key: String) throws -> Value
        where Value: RawRepresentable

    /// Sets `RawRepresentable` with the key.
    func setRawRepresentable<Value>(key: String, value: Value)
        where Value: RawRepresentable

    /// Deletes `RawRepresentable` associated with the key.
    func deleteRawRepresentable(key: String)

    // MARK: Operations - Codable
    /// Returns `Codable` associated with the key.
    func getCodable<Value>(key: String) throws -> Value
        where Value: Decodable

    /// Sets `Codable` with the key.
    func setCodable<Value>(key: String, value: Value) throws
        where Value: Encodable

    /// Deletes `Codable` associated with the key.
    func deleteCodable(key: String)
}
