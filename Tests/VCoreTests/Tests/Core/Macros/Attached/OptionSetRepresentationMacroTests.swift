//
//  OptionSetRepresentationMacroTests.swift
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
nonisolated final class OptionSetRepresentationMacroTests: XCTestCase {
    // MARK: Properties
    private let macros: [String: any Macro.Type] = ["OptionSetRepresentation": OptionSetRepresentationMacro.self]

    // MARK: Tests
    func testSimpleStruct() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation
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

                    internal typealias RawValue = Int

                    internal let rawValue: RawValue

                    internal init() {
                        self.rawValue = 0
                    }

                    internal init(rawValue: RawValue) {
                        self.rawValue = rawValue
                    }

                    internal static let male: Self = .init(rawValue: 1 << Options.male.rawValue)

                    internal static let female: Self = .init(rawValue: 1 << Options.female.rawValue)

                    internal static let all: Self = [
                        .male,
                        .female
                    ]
                }

                nonisolated extension Gender: OptionSet {
                }
                """,
            macros: macros
        )
    }

    func testNonStruct() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation
            nonisolated enum Gender {
                case male
                case female
            }
            """,
            expandedSource:
                """
                nonisolated enum Gender {
                    case male
                    case female
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "'OptionSetRepresentation' macro can only be applied to 'struct's",
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testAccessLevelModifierParameter() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation
            public nonisolated struct Gender: Sendable {
                private nonisolated enum Options: Int {
                    case male
                    case female
                }
            }
            """,
            expandedSource:
                """
                public nonisolated struct Gender: Sendable {
                    private nonisolated enum Options: Int {
                        case male
                        case female
                    }

                    public typealias RawValue = Int

                    public let rawValue: RawValue

                    public init() {
                        self.rawValue = 0
                    }

                    public init(rawValue: RawValue) {
                        self.rawValue = rawValue
                    }

                    public static let male: Self = .init(rawValue: 1 << Options.male.rawValue)

                    public static let female: Self = .init(rawValue: 1 << Options.female.rawValue)

                    public static let all: Self = [
                        .male,
                        .female
                    ]
                }

                nonisolated extension Gender: OptionSet {
                }
                """,
            macros: macros
        )

        assertMacroExpansion(
            """
            @OptionSetRepresentation(
                accessLevelModifier: .fileprivate
            )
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

                    fileprivate typealias RawValue = Int

                    fileprivate let rawValue: RawValue

                    fileprivate init() {
                        self.rawValue = 0
                    }

                    fileprivate init(rawValue: RawValue) {
                        self.rawValue = rawValue
                    }

                    fileprivate static let male: Self = .init(rawValue: 1 << Options.male.rawValue)

                    fileprivate static let female: Self = .init(rawValue: 1 << Options.female.rawValue)

                    fileprivate static let all: Self = [
                        .male,
                        .female
                    ]
                }

                nonisolated extension Gender: OptionSet {
                }
                """,
            macros: macros
        )
    }

    func testEmptyStruct() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation
            nonisolated struct Gender {}
            """,
            expandedSource:
                """
                nonisolated struct Gender {}
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "Options 'enum' listing all the options not found",
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    func testNoRawType() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation
            nonisolated struct Gender {
                private nonisolated enum Options {
                    case male
                    case female
                }
            }
            """,
            expandedSource:
                """
                nonisolated struct Gender {
                    private nonisolated enum Options {
                        case male
                        case female
                    }
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "Options 'enum' doesn't have a raw type",
                    line: 3,
                    column: 5
                )
            ],
            macros: macros
        )
    }

    func testAlreadyConformsToOptionSet() {
        do {
            assertMacroExpansion(
                """
                @OptionSetRepresentation
                nonisolated struct Gender: OptionSet {
                    private nonisolated enum Options: Int {
                        case male
                        case female
                    }
                }
                """,
                expandedSource:
                    """
                    nonisolated struct Gender: OptionSet {
                        private nonisolated enum Options: Int {
                            case male
                            case female
                        }

                        internal typealias RawValue = Int

                        internal let rawValue: RawValue

                        internal init() {
                            self.rawValue = 0
                        }

                        internal init(rawValue: RawValue) {
                            self.rawValue = rawValue
                        }

                        internal static let male: Self = .init(rawValue: 1 << Options.male.rawValue)

                        internal static let female: Self = .init(rawValue: 1 << Options.female.rawValue)

                        internal static let all: Self = [
                            .male,
                            .female
                        ]
                    }
                    """,
                macros: macros
            )
        }

        do {
            assertMacroExpansion(
                """
                @OptionSetRepresentation
                nonisolated struct Gender: OptionSet, Foo {
                    private nonisolated enum Options: Int {
                        case male
                        case female
                    }
                }
                """,
                expandedSource:
                    """
                    nonisolated struct Gender: OptionSet, Foo {
                        private nonisolated enum Options: Int {
                            case male
                            case female
                        }

                        internal typealias RawValue = Int

                        internal let rawValue: RawValue

                        internal init() {
                            self.rawValue = 0
                        }

                        internal init(rawValue: RawValue) {
                            self.rawValue = rawValue
                        }

                        internal static let male: Self = .init(rawValue: 1 << Options.male.rawValue)

                        internal static let female: Self = .init(rawValue: 1 << Options.female.rawValue)

                        internal static let all: Self = [
                            .male,
                            .female
                        ]
                    }
                    
                    nonisolated extension Gender: OptionSet {
                    }
                    """,
                macros: macros
            )
        }
    }

    func testSameLineCases() {
        assertMacroExpansion(
            """
            @OptionSetRepresentation
            nonisolated struct Gender {
                private nonisolated enum Options: Int {
                    case male, female
                }
            }
            """,
            expandedSource:
                """
                nonisolated struct Gender {
                    private nonisolated enum Options: Int {
                        case male, female
                    }

                    internal typealias RawValue = Int

                    internal let rawValue: RawValue

                    internal init() {
                        self.rawValue = 0
                    }

                    internal init(rawValue: RawValue) {
                        self.rawValue = rawValue
                    }

                    internal static let male: Self = .init(rawValue: 1 << Options.male.rawValue)

                    internal static let female: Self = .init(rawValue: 1 << Options.female.rawValue)

                    internal static let all: Self = [
                        .male,
                        .female
                    ]
                }

                nonisolated extension Gender: OptionSet {
                }
                """,
            macros: macros
        )
    }
}

#endif
