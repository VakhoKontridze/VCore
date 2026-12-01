//
//  UnknownCaseTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

import Foundation
import Testing
@testable import VCore

struct UnknownCaseTests {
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

    // MARK: Types
    private enum FixtureDTO: String, UnknownCaseCodable {
        case first
        case second
        case unknown
    }
}
