//
//  MemberwiseInitializableMacroDiagnosticsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

// XCTest, as `assertMacroExpansion` is XCTest-only

#if !(os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))

import Foundation
import SwiftSyntax
import SwiftSyntaxMacros
import SwiftSyntaxMacrosGenericTestSupport
import SwiftSyntaxMacrosTestSupport
@testable import VCoreMacrosImplementation
import XCTest

nonisolated final class MemberwiseInitializableMacroDiagnosticsTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["MemberwiseInitializable": MemberwiseInitializableMacro.self]

    // MARK: Tests
    func testInvalidAccessLevelModifier() {
        assertDiagnostic(
            arguments: "accessLevelModifier: .foo",
            message: "Invalid 'accessLevelModifier' parameter",
            column: 26
        )
    }

    func testInvalidExternalParameterNames() {
        assertDiagnostic(
            arguments: "externalParameterNames: 1",
            message: "Invalid 'externalParameterNames' parameter",
            column: 26
        )
    }

    func testInvalidExternalParameterNameKey() {
        assertDiagnostic(
            arguments: #"externalParameterNames: [1: "b"]"#,
            message: "Invalid key",
            column: 51
        )
    }

    func testInvalidExternalParameterNameValue() {
        assertDiagnostic(
            arguments: #"externalParameterNames: ["a": 1]"#,
            message: "Invalid value",
            column: 51
        )
    }

    func testInvalidParameterDefaultValues() {
        assertDiagnostic(
            arguments: "parameterDefaultValues: 1",
            message: "Invalid 'parameterDefaultValues' parameter",
            column: 26
        )
    }

    func testInvalidParameterDefaultValueKey() {
        assertDiagnostic(
            arguments: "parameterDefaultValues: [1: .omit]",
            message: "Invalid key",
            column: 51
        )
    }

    func testInvalidParameterDefaultValue() {
        assertDiagnostic(
            arguments: #"parameterDefaultValues: ["a": 1]"#,
            message: "Invalid value",
            column: 51
        )
    }

    func testInvalidParameterDefaultValueWithoutArgument() {
        assertDiagnostic(
            arguments: #"parameterDefaultValues: ["a": .value()]"#,
            message: "Invalid value",
            column: 51
        )
    }

    func testNilDefaultValueOnNonOptionalProperty() {
        assertMacroExpansion(
            """
            @MemberwiseInitializable(parameterDefaultValues: ["a": .nil])
            nonisolated struct Model {
                let a: Int
            }
            """,
            expandedSource:
                """
                nonisolated struct Model {
                    let a: Int
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'nil' can only be used as a default value of an 'Optional' property. 'a' is not 'Optional'.",
                    line: 3,
                    column: 5
                )
            ],
            macros: macros
        )
    }

    func testNilDefaultValueAsWildcard() {
        assertDiagnostic(
            arguments: #"parameterDefaultValues: ["*": .nil]"#,
            message: "'nil' can not be used as a wildcard value",
            column: 1
        )
    }

    func testInvalidExcludedParameters() {
        assertDiagnostic(
            arguments: "excludedParameters: 1",
            message: "Invalid 'excludedParameters' parameter",
            column: 26
        )
    }

    func testInvalidExcludedParameter() {
        assertDiagnostic(
            arguments: "excludedParameters: [1]",
            message: "Invalid value",
            column: 47
        )
    }

    func testInvalidComment() {
        assertDiagnostic(
            arguments: "comment: 1",
            message: "Invalid 'comment' parameter",
            column: 26
        )
    }

    // MARK: Helpers
    private func assertDiagnostic(
        arguments: String,
        message: String,
        column: Int,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        assertMacroExpansion(
            """
            @MemberwiseInitializable(\(arguments))
            nonisolated struct Model {
                let a: Int
            }
            """,
            expandedSource:
                """
                nonisolated struct Model {
                    let a: Int
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: message, line: 1, column: column)
            ],
            macros: macros,
            file: file,
            line: line
        )
    }
}

#endif
