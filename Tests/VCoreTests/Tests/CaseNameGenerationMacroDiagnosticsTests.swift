//
//  CaseNameGenerationMacroDiagnosticsTests.swift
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

nonisolated final class CaseNameGenerationMacroDiagnosticsTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["CaseNameGeneration": CaseNameGenerationMacro.self]

    // MARK: Tests
    func testInvalidAccessLevelModifier() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(accessLevelModifier: .foo)
            nonisolated enum Model {
                case a
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid 'accessLevelModifier' parameter", line: 1, column: 21)
            ],
            macros: macros
        )
    }

    func testInvalidRawType() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(rawType: .self)
            nonisolated enum Model {
                case a
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid 'rawType' parameter", line: 1, column: 21)
            ],
            macros: macros
        )
    }

    func testInvalidConformances() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(conformances: 1)
            nonisolated enum Model {
                case a
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid 'conformances' parameter", line: 1, column: 21)
            ],
            macros: macros
        )
    }

    func testInvalidConformance() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(conformances: [.self])
            nonisolated enum Model {
                case a
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid value", line: 1, column: 36)
            ],
            macros: macros
        )
    }
}

#endif
