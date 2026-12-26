//
//  StringHexColorRGBValuesTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Foundation
import Testing
@testable import VCoreShared

nonisolated struct StringHexColorRGBValuesTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: "#007AFF",
                expectedRed: 0,
                expectedGreen: 122,
                expectedBlue: 255
            ),
            (
                input: "007AFF",
                expectedRed: 0,
                expectedGreen: 122,
                expectedBlue: 255
            ),
            (
                input: "007aff",
                expectedRed: 0,
                expectedGreen: 122,
                expectedBlue: 255
            ),
            (
                input: " #007AFF\n",
                expectedRed: 0,
                expectedGreen: 122,
                expectedBlue: 255
            ),
            (
                input: "FF8000",
                expectedRed: 255,
                expectedGreen: 128,
                expectedBlue: 0
            ),
            (
                input: "000000",
                expectedRed: 0,
                expectedGreen: 0,
                expectedBlue: 0
            ),
            (
                input: "FFFFFF",
                expectedRed: 255,
                expectedGreen: 255,
                expectedBlue: 255
            )
        ]
    )
    func readsRGBValues(
        input: String,
        expectedRed: Int,
        expectedGreen: Int,
        expectedBlue: Int
    ) throws {
        let output: (red: CGFloat, green: CGFloat, blue: CGFloat) = try #require(input._hexColorRGBValues())

        #expect(output.red == CGFloat(expectedRed) / 255)
        #expect(output.green == CGFloat(expectedGreen) / 255)
        #expect(output.blue == CGFloat(expectedBlue) / 255)
    }

    @Test(
        arguments: [
            "",
            "#",
            "12345",
            "1234567",
            "#000000007AFF",
            "GGGGGG",
            "12345G",
            "#12345G",
            "0x1234",
            "+12345",
            "-12345",
            "# 12345",
            "12 456",
            "\u{FF11}\u{FF12}\u{FF13}\u{FF14}\u{FF15}\u{FF16}"
        ]
    )
    func returnsNilForStringThatIsNotSixHexDigits(input: String) {
        #expect(input._hexColorRGBValues() == nil)
    }
}
