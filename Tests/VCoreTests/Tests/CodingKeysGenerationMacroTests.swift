//
//  CodingKeysGenerationMacroTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 08.01.24.
//

#if !(os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))

import Foundation
import SwiftSyntax
import SwiftSyntaxMacros
import SwiftSyntaxMacrosGenericTestSupport
import SwiftSyntaxMacrosTestSupport
@testable import VCoreMacrosImplementation
import XCTest

// XCTest stays, as macro expansion tests run through `assertMacroExpansion`
nonisolated final class CodingKeysGenerationMacroTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["CodingKeysGeneration": CodingKeysGenerationMacro.self]

    // MARK: Tests
    func testSimpleDeclaration() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty let one: Int
                @CKGProperty let two: String
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty let one: Int
                    @CKGProperty let two: String

                    internal nonisolated enum CodingKeys: String, CodingKey {
                        case one
                        case two
                    }
                }
                """,
            macros: macros
        )
    }

    func testPropertyKeysDeclaration() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty("one_") let one: Int
                @CKGProperty("two_") let two: String
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty("one_") let one: Int
                    @CKGProperty("two_") let two: String

                    internal nonisolated enum CodingKeys: String, CodingKey {
                        case one = "one_"
                        case two = "two_"
                    }
                }
                """,
            macros: macros
        )
    }

    func testAccessLevelModifierParameter() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            public nonisolated struct Model: Sendable, Encodable {
                @CKGProperty public let one: Int
                @CKGProperty public let two: String
            }
            """,
            expandedSource:
                """
                public nonisolated struct Model: Sendable, Encodable {
                    @CKGProperty public let one: Int
                    @CKGProperty public let two: String

                    public nonisolated enum CodingKeys: String, CodingKey {
                        case one
                        case two
                    }
                }
                """,
            macros: macros
        )

        assertMacroExpansion(
            """
            @CodingKeysGeneration(accessLevelModifier: .private)
            nonisolated struct Model: Encodable {
                @CKGProperty let one: Int
                @CKGProperty let two: String
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty let one: Int
                    @CKGProperty let two: String

                    private nonisolated enum CodingKeys: String, CodingKey {
                        case one
                        case two
                    }
                }
                """,
            macros: macros
        )
    }

    func testOtherMembers() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty let one: Int
                var two: Int { one * 2 }
                
                var attributes: [String: Any] = [:]

                func foo() {}
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty let one: Int
                    var two: Int { one * 2 }
                    
                    var attributes: [String: Any] = [:]

                    func foo() {}

                    internal nonisolated enum CodingKeys: String, CodingKey {
                        case one
                    }
                }
                """,
            macros: macros
        )
    }

    func testNonProperties() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty func one() {}
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty func one() {}
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'CKGProperty' macro can only be applied to variables",
                    line: 3,
                    column: 5
                )
            ],
            macros: macros
        )
    }

    func testSameLineProperties() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty("one+two") let one, two: Int
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty("one+two") let one, two: Int
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "Only one property declaration is allowed per line",
                    line: 3,
                    column: 5
                )
            ],
            macros: macros
        )
    }

    func testNoProperties() {
        assertMacroExpansion( // Compiler will handle errors
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {}
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {

                    internal nonisolated enum CodingKeys: String, CodingKey {
                    }
                }
                """,
            macros: macros
        )

        assertMacroExpansion( // Compiler will handle errors
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                let one: Int
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    let one: Int

                    internal nonisolated enum CodingKeys: String, CodingKey {
                    }
                }
                """,
            macros: macros
        )
    }

    func testInvalidProperties() {
        assertMacroExpansion(
            """
            @CodingKeysGeneration
            nonisolated struct Model: Encodable {
                @CKGProperty var one: Int { 0 }
            }
            """,
            expandedSource:
                """
                nonisolated struct Model: Encodable {
                    @CKGProperty var one: Int { 0 }
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'CKGProperty' macro can not be applied to computed properties",
                    line: 3,
                    column: 5
                )
            ],
            macros: macros
        )
    }
}

#endif
