//
//  AbsoluteFractionMeasurementTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 16.07.24.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct AbsoluteFractionMeasurementTests {
    // MARK: Tests
    @Test
    func convertsAbsoluteToFraction() {
        #expect(AbsoluteFractionMeasurement.absolute(300).toFraction(dimension: 600) == 0.5)
    }

    @Test
    func convertsFractionToAbsolute() {
        #expect(AbsoluteFractionMeasurement.fraction(0.5).toAbsolute(dimension: 600) == 300)
    }

    @Test
    func returnsZeroFractionForZeroDimension() {
        #expect(AbsoluteFractionMeasurement.absolute(300).toFraction(dimension: 0) == 0)
    }
}
