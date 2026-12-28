//
//  ModuleVersionTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 17.06.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ModuleVersionTests {
    // MARK: Tests - Initializer
    @Test
    func returnsNilForMissingString() {
        #expect(ModuleVersion(string: nil) == nil)
    }

    @Test(
        arguments: [
            "",
            "A",
            "1.0.A",
            "1.0.0.0",
            "1..2",
            ".5",
            "1.",
            ".",
            "1.2.",
            "99999999999999999999.1"
        ]
    )
    func returnsNilForInvalidString(input: String) {
        #expect(ModuleVersion(string: input) == nil)
    }

    @Test(
        arguments: [
            (
                input: "1",
                expectedOutput: ModuleVersion(1, 0, nil)
            ),
            (
                input: "1.0",
                expectedOutput: ModuleVersion(1, 0, nil)
            ),
            (
                input: "1.0.0",
                expectedOutput: ModuleVersion(1, 0, 0)
            ),
            (
                input: "12.34.56",
                expectedOutput: ModuleVersion(12, 34, 56)
            )
        ]
    )
    func initializesWithString(
        input: String,
        expectedOutput: ModuleVersion
    ) {
        #expect(ModuleVersion(string: input) == expectedOutput)
    }

    @Test
    func keepsMissingPatchOnInitializingWithString() {
        #expect(ModuleVersion(string: "1.2")?.patch == nil)
        #expect(ModuleVersion(string: "1.2.0")?.patch == 0)
    }

    // MARK: Tests - Properties
    @Test
    func unwrapsPatch() {
        #expect(ModuleVersion(1, 2).patchUnwrapped == 0)
        #expect(ModuleVersion(1, 2, 3).patchUnwrapped == 3)
    }

    @Test
    func identifiesWithVersionString() {
        #expect(ModuleVersion(1, 2).id == "1.2")
        #expect(ModuleVersion(1, 2, 3).id == "1.2.3")
    }

    // MARK: Tests - Comparison
    @Test(
        arguments: Self.orderedVersions.indices,
        Self.orderedVersions.indices
    )
    func comparesByMajorMinorAndPatch(lhsIndex: Int, rhsIndex: Int) {
        let lhs: ModuleVersion = Self.orderedVersions[lhsIndex]
        let rhs: ModuleVersion = Self.orderedVersions[rhsIndex]

        #expect((lhs < rhs) == (lhsIndex < rhsIndex))
        #expect((lhs == rhs) == (lhsIndex == rhsIndex))
    }

    @Test
    func treatsMissingPatchAsZeroOnComparing() {
        #expect(ModuleVersion(1, 0) == ModuleVersion(1, 0, 0))
        #expect(!(ModuleVersion(1, 0) < ModuleVersion(1, 0, 0)))
        #expect(ModuleVersion(1, 0) < ModuleVersion(1, 0, 1))
    }

    // MARK: Tests - Hashing
    @Test
    func hashesMissingPatchAsZero() {
        let versions: Set<ModuleVersion> = [
            ModuleVersion(1, 0),
            ModuleVersion(1, 0, 0),
            ModuleVersion(1, 0, 1)
        ]

        #expect(versions.count == 2)
        #expect(ModuleVersion(1, 0).hashValue == ModuleVersion(1, 0, 0).hashValue)
    }

    // MARK: Tests - Formatting
    @Test(
        arguments: [
            (
                input: ModuleVersion(1, 0),
                showsPatch: false,
                expectedOutput: "1.0"
            ),
            (
                input: ModuleVersion(1, 0),
                showsPatch: true,
                expectedOutput: "1.0.0"
            ),
            (
                input: ModuleVersion(1, 0, 0),
                showsPatch: false,
                expectedOutput: "1.0"
            ),
            (
                input: ModuleVersion(1, 0, 0),
                showsPatch: true,
                expectedOutput: "1.0.0"
            ),
            (
                input: ModuleVersion(1, 2, 3),
                showsPatch: false,
                expectedOutput: "1.2.3"
            ),
            (
                input: ModuleVersion(1, 2, 3),
                showsPatch: true,
                expectedOutput: "1.2.3"
            )
        ]
    )
    func formatsVersionString(
        input: ModuleVersion,
        showsPatch: Bool,
        expectedOutput: String
    ) {
        #expect(input.versionString(showsPatch: showsPatch) == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: "1",
                expectedOutput: "1.0"
            ),
            (
                input: "1.0",
                expectedOutput: "1.0"
            ),
            (
                input: "1.0.0",
                expectedOutput: "1.0"
            ),
            (
                input: "1.0.1",
                expectedOutput: "1.0.1"
            )
        ]
    )
    func describesParsedVersion(
        input: String,
        expectedOutput: String
    ) {
        #expect(ModuleVersion(string: input)?.description == expectedOutput)
    }

    // MARK: Fixtures
    private static let orderedVersions: [ModuleVersion] = [
        ModuleVersion(1, 0),
        ModuleVersion(1, 0, 1),
        ModuleVersion(1, 0, 2),
        ModuleVersion(1, 1),
        ModuleVersion(2, 0)
    ]
}
