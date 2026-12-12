//
//  CodingKeysGenerationMacroDiagnosticsTests.swift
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

nonisolated final class CodingKeysGenerationMacroDiagnosticsTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["CodingKeysGeneration": CodingKeysGenerationMacro.self]

    // MARK: Tests
    func testInvalidAccessLevelModifier() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration(accessLevelModifier: .foo)
            nonisolated struct Model: Encodable {
                let one: Int
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    let one: Int
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid 'accessLevelModifier' parameter", line: 1, column: 23)
            ],
            macros: macros
        )
    }

    func testInvalidCodingKey() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty(1) let one: Int
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty(1) let one: Int
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid coding key", line: 3, column: 5)
            ],
            macros: macros
        )
    }

    func testInvalidPropertyName() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty let (one, two): (Int, Int)
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty let (one, two): (Int, Int)
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid property name", line: 3, column: 5)
            ],
            macros: macros
        )
    }
}

#endif
