//
//  UIntHexColorRGBValuesTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Foundation
import Testing
@testable import VCoreShared

nonisolated struct UIntHexColorRGBValuesTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: 0x007AFF as UInt,
                expectedRed: 0,
                expectedGreen: 122,
                expectedBlue: 255
            ),
            (
                input: 0x000000007AFF as UInt,
                expectedRed: 0,
                expectedGreen: 122,
                expectedBlue: 255
            ),
            (
                input: 0xFF8000 as UInt,
                expectedRed: 255,
                expectedGreen: 128,
                expectedBlue: 0
            ),
            (
                input: 0x000000 as UInt,
                expectedRed: 0,
                expectedGreen: 0,
                expectedBlue: 0
            ),
            (
                input: 0xFFFFFF as UInt,
                expectedRed: 255,
                expectedGreen: 255,
                expectedBlue: 255
            )
        ]
    )
    func readsRGBValues(
        input: UInt,
        expectedRed: Int,
        expectedGreen: Int,
        expectedBlue: Int
    ) {
        let output: (red: CGFloat, green: CGFloat, blue: CGFloat) = input._hexColorRGBValues()

        #expect(output.red == CGFloat(expectedRed) / 255)
        #expect(output.green == CGFloat(expectedGreen) / 255)
        #expect(output.blue == CGFloat(expectedBlue) / 255)
    }
}
