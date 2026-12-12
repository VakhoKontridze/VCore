//
//  UnknownCaseTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct UnknownCaseTests {
    // MARK: Tests - Unknown Case Decodable
    @Test
    func decodesKnownCase() throws {
        let output: [FixtureDTO] = try JSONDecoder().decode(from: Data(#"["first"]"#.utf8))

        #expect(output == [.first])
    }

    @Test(
        .enabled(if: ProcessInfo.processInfo.isTestsRun) // `swift test` doesn't set `XCTestConfigurationFilePath`, so the assertion on an unknown value would trap there
    )
    func decodesUnknownCaseAsUnknown() throws {
        let output: [FixtureDTO] = try JSONDecoder().decode(from: Data(#"["third"]"#.utf8))

        #expect(output == [.unknown])
    }

    // MARK: Tests - Unknown Case Codable
    @Test
    func encodesKnownCase() throws {
        let data: Data = try JSONEncoder().encode([FixtureDTO.second])

        #expect(
            String(
                decoding: data,
                as: UTF8.self
            ) == #"["second"]"#
        )
    }

    @Test
    func throwsOnEncodingUnknownCase() {
        #expect(throws: UnknownCaseEncodingError.unknownCase) {
            try JSONEncoder().encode([FixtureDTO.unknown])
        }
    }

    // MARK: Tests - Unknown Case Representable
    @Test
    func identifiesUnknownCase() {
        #expect(FixtureDomain.unknown.isUnknown)
        #expect(!FixtureDomain.first.isUnknown)
        #expect(!FixtureDomain.second.isUnknown)
    }

    @Test
    func listsKnownCasesWithoutUnknown() {
        #expect(FixtureDomain.knownCases == [.first, .second])
    }

    // MARK: Tests - Contains Unknown Keys
    @Test
    func reportsNoUnknownKeysWhenEveryKeyIsKnown() throws {
        let output: FixtureObject = try JSONDecoder().decode(from: Data(#"{"id": 1, "name": "a"}"#.utf8))

        #expect(!output.containsUnknownKeys)
    }

    @Test
    func reportsNoUnknownKeysForMissingKnownKeys() throws {
        let output: FixtureObject = try JSONDecoder().decode(from: Data(#"{}"#.utf8))

        #expect(!output.containsUnknownKeys)
    }

    @Test(
        .enabled(if: ProcessInfo.processInfo.isTestsRun) // `swift test` doesn't set `XCTestConfigurationFilePath`, so the assertion on an unknown key would trap there
    )
    func reportsUnknownKeys() throws {
        let output: FixtureObject = try JSONDecoder().decode(from: Data(#"{"id": 1, "extra": 2}"#.utf8))

        #expect(output.containsUnknownKeys)
    }

    // MARK: Types
    nonisolated private enum FixtureDTO: String, UnknownCaseCodable {
        case first
        case second
        case unknown
    }

    nonisolated private enum FixtureDomain: UnknownCaseRepresentable {
        case first
        case second
        case unknown
    }

    nonisolated private struct FixtureObject: Decodable {
        // MARK: Properties
        let containsUnknownKeys: Bool

        // MARK: Initializers
        init(from decoder: any Decoder) throws {
            self.containsUnknownKeys = try decoder.containsUnknownKeys(
                knownKeys: ["id", "name"],
                type: Self.self
            )
        }
    }
}
