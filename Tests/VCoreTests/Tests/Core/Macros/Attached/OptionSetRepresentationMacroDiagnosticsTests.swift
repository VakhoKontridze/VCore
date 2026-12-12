//
//  OptionSetRepresentationMacroDiagnosticsTests.swift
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

nonisolated final class OptionSetRepresentationMacroDiagnosticsTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["OptionSetRepresentation": OptionSetRepresentationMacro.self]

    // MARK: Tests
    func testInvalidAccessLevelModifier() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation(accessLevelModifier: .foo)
            nonisolated struct Gender {
                private nonisolated enum Options: Int {
                    case male
                    case female
                }
            }
            """,
            expandedSource:
                """
                nonisolated struct Gender {
                    private nonisolated enum Options: Int {
                        case male
                        case female
                    }
                }
                """,
            diagnostics: [
                DiagnosticSpec(message: "Invalid 'accessLevelModifier' parameter", line: 1, column: 26)
            ],
            macros: macros
        )
    }
}

#endif
