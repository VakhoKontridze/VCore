//
//  DefaultUserDefaultsServiceTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct DefaultUserDefaultsServiceTests {
    // MARK: Tests - Value
    @Test
    func throwsFailedToGetForMissingKey() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        #expect(throws: UserDefaultsServiceError.failedToGet) {
            let _: Int = try service.get(key: "key")
        }
    }

    @Test
    func throwsCastingErrorForValueOfAnotherType() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        service.set(key: "key", value: "text")

        #expect(throws: CastingError.self) {
            let _: Int = try service.get(key: "key")
        }
    }

    // MARK: Tests - Raw Representable
    @Test
    func storesRawValueOfRawRepresentable() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        service.setRawRepresentable(key: "key", value: Direction.south)

        let output: Direction = try service.getRawRepresentable(key: "key")

        #expect(defaults.userDefaults.integer(forKey: "key") == 2)
        #expect(output == .south)
    }

    @Test
    func throwsFailedToGetForUnknownRawValue() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        service.set(key: "key", value: 99)

        #expect(throws: UserDefaultsServiceError.failedToGet) {
            let _: Direction = try service.getRawRepresentable(key: "key")
        }
    }

    @Test
    func throwsCastingErrorForRawValueOfAnotherType() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        service.set(key: "key", value: "text")

        #expect(throws: CastingError.self) {
            let _: Direction = try service.getRawRepresentable(key: "key")
        }
    }

    // MARK: Tests - Codable
    @Test
    func roundTripsCodable() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        try service.setCodable(key: "key", value: Profile(name: "Name", age: 30))

        let output: Profile = try service.getCodable(key: "key")

        #expect(output == Profile(name: "Name", age: 30))
    }

    @Test
    func throwsFailedToSetWhenEncodingFails() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        #expect(throws: UserDefaultsServiceError.failedToSet) {
            try service.setCodable(key: "key", value: Double.nan)
        }

        #expect(defaults.userDefaults.object(forKey: "key") == nil)
    }

    @Test
    func throwsFailedToGetWhenDecodingFails() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        service.set(key: "key", value: Data("not json".utf8))

        #expect(throws: UserDefaultsServiceError.failedToGet) {
            let _: Profile = try service.getCodable(key: "key")
        }
    }

    @Test
    func throwsFailedToGetForMissingCodable() throws {
        let defaults: IsolatedUserDefaults = try .init()
        let service: DefaultUserDefaultsService = .init(userDefaults: defaults.userDefaults)

        #expect(throws: UserDefaultsServiceError.failedToGet) {
            let _: Profile = try service.getCodable(key: "key")
        }
    }

    // MARK: Types
    private enum Direction: Int {
        case north = 1
        case south = 2
    }

    nonisolated private struct Profile: Codable, Equatable {
        let name: String
        let age: Int
    }

    // `UserDefaults` of a throwaway suite, removed together with its owner
    nonisolated private final class IsolatedUserDefaults: @unchecked Sendable {
        // MARK: Properties
        let userDefaults: UserDefaults

        private let suiteName: String

        // MARK: Initializers
        init() throws {
            let suiteName: String = "com.vakhtang-kontridze.vcore.tests.\(UUID().uuidString)"

            self.suiteName = suiteName
            self.userDefaults = try #require(UserDefaults(suiteName: suiteName))
        }

        deinit {
            userDefaults.removePersistentDomain(forName: suiteName)
        }
    }
}
