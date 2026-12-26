//
//  ColorMacroDiagnosticsTests.swift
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

nonisolated final class ColorMacroDiagnosticsTests: XCTestCase {
    // MARK: Properties
    private let hexStringMacros: [String: any Macro.Type] = ["color": ColorMacro_InitWithHexString.self]
    private let hexUIntMacros: [String: any Macro.Type] = ["color": ColorMacro_InitWithHexUInt.self]

    // MARK: Tests - Hex String
    func testHexStringInvalidColorSpace() {
        assertDiagnostic(
            source: ##"#color(1, hex: "#007AFF")"##,
            message: "Invalid 'colorSpace' parameter",
            macros: hexStringMacros
        )
    }

    func testHexStringInvalidOpacity() {
        assertDiagnostic(
            source: ##"#color(hex: "#007AFF", opacity: "1")"##,
            message: "Invalid 'opacity' parameter",
            macros: hexStringMacros
        )
    }

    func testHexStringWithCharactersThatAreNotHexDigits() {
        assertDiagnostic(
            source: #"#color(hex: "GGGGGG")"#,
            message: "Invalid 'hex' parameter",
            macros: hexStringMacros
        )
    }

    func testHexStringMissingHex() {
        assertDiagnostic(
            source: "#color(.sRGB)",
            message: "Invalid 'hex' parameter",
            macros: hexStringMacros
        )
    }

    // MARK: Tests - Hex UInt
    func testHexUIntInvalidColorSpace() {
        assertDiagnostic(
            source: "#color(1, hex: 0x007AFF)",
            message: "Invalid 'colorSpace' parameter",
            macros: hexUIntMacros
        )
    }

    func testHexUIntInvalidOpacity() {
        assertDiagnostic(
            source: #"#color(hex: 0x007AFF, opacity: "1")"#,
            message: "Invalid 'opacity' parameter",
            macros: hexUIntMacros
        )
    }

    func testHexUIntInvalidHex() {
        assertDiagnostic(
            source: #"#color(hex: "007AFF")"#,
            message: "Invalid 'hex' parameter",
            macros: hexUIntMacros
        )
    }

    func testHexUIntMissingHex() {
        assertDiagnostic(
            source: "#color(.sRGB)",
            message: "Invalid 'hex' parameter",
            macros: hexUIntMacros
        )
    }

    // MARK: Helpers
    private func assertDiagnostic(
        source: String,
        message: String,
        macros: [String: any Macro.Type],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        assertMacroExpansion(
            "let color: Color = \(source)",
            expandedSource: "let color: Color = \(source)",
            diagnostics: [
                DiagnosticSpec(message: message, line: 1, column: 20)
            ],
            macros: macros,
            file: file,
            line: line
        )
    }
}

#endif
