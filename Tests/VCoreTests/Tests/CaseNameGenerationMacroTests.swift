//
//  CaseNameGenerationMacroTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 28/4/26.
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
nonisolated final class CaseNameGenerationMacroTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["CaseNameGeneration": CaseNameGenerationMacro.self]

    // MARK: Tests
    func testSimpleDeclaration() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            nonisolated enum Model {
                case a
                case b
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                    case b
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testAssociatedValues() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            nonisolated enum Model {
                case a(Int)
                case b(a: Int, b: String)
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a(Int)
                    case b(a: Int, b: String)
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testEmptyEnum() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            nonisolated enum Model {}
            """,
            expandedSource:
                """
                nonisolated enum Model {
                
                    internal nonisolated enum Name {
                    }
                }
                """,
            macros: macros
        )
    }

    func testAccessLevelModifierParameter() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            public nonisolated enum Model {
                case a
                case b
            }
            """,
            expandedSource:
                """
                public nonisolated enum Model {
                    case a
                    case b
                
                    public func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    public func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    public nonisolated enum Name {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testRawTypeParameter() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(
                rawType: String.self
            )
            nonisolated enum Model {
                case a
                case b
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                    case b
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name: String {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testConformancesParameter() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(
                conformances: [CaseIterable.self]
            )
            nonisolated enum Model {
                case a
                case b
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                    case b
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name: CaseIterable {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testRawTypeAndConformancesParameters() {
        assertMacroExpansion(
            """
            @CaseNameGeneration(
                rawType: String.self, 
                conformances: [CaseIterable.self, Sendable.self]
            )
            nonisolated enum Model {
                case a
                case b
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                    case b
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name: String, CaseIterable, Sendable {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testOtherMembers() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            nonisolated enum Model {
                case a
                case b
            
                var foo: Int { 0 }
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a
                    case b
                
                    var foo: Int { 0 }
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name {
                        case a
                        case b
                    }
                }
                """,
            macros: macros
        )
    }

    func testSameLineCases() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            nonisolated enum Model {
                case a, b
                case c
            }
            """,
            expandedSource:
                """
                nonisolated enum Model {
                    case a, b
                    case c
                
                    internal func toName() -> Name {
                        switch self {
                        case .a:
                            .a
                        case .b:
                            .b
                        case .c:
                            .c
                        }
                    }
                
                    internal func `is`(_ name: Name) -> Bool {
                        toName() == name
                    }

                    internal nonisolated enum Name {
                        case a
                        case b
                        case c
                    }
                }
                """,
            macros: macros
        )
    }

    func testNonEnum() {
        assertMacroExpansion(
            """
            @CaseNameGeneration
            nonisolated struct Model {}
            """,
            expandedSource:
                """
                nonisolated struct Model {}
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'CaseNameGeneration' macro can only be applied to 'enum's",
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }
}

#endif
