//
//  ColorLightenAndDarkenTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 09.05.22.
//

import SwiftUI
import Testing
@testable import VCore

nonisolated struct ColorLightenedAndDarkenedTests {
    // MARK: Tests
    @Test
    func lightensColor() {
        let color: Color = .init(
            red: 0.5,
            green: 0.5,
            blue: 0.5,
            opacity: 1
        )

        let values: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) = color.lightened(by: 0.1).rgbaValues

        // Direct comparison gives floating-point issues, so equality with tolerance must be used
        #expect(values.red == 0.6)
        #expect(values.green == 0.6)
        #expect(values.blue == 0.6)

        #expect(
            areEqual(
                values.alpha,
                1,
                tolerance: pow(10, -5)
            )
        )
    }

    @Test
    func darkensColor() {
        let color: Color = .init(
            red: 0.5,
            green: 0.5,
            blue: 0.5,
            opacity: 1
        )

        let values: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) = color.darkened(by: 0.1).rgbaValues

        // Direct comparison gives floating-point issues, so equality with tolerance must be used
        #expect(values.red == 0.4)
        #expect(values.green == 0.4)
        #expect(values.blue == 0.4)

        #expect(
            areEqual(
                values.alpha,
                1,
                tolerance: pow(10, -5)
            )
        )
    }
}
