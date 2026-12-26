//
//  PointPixelMeasurementTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.08.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct PointPixelMeasurementTests {
    // MARK: Tests
    @Test
    func convertsPixelsToPoints() {
        #expect(PointPixelMeasurement.pixels(3).toPoints(scale: 3) == 1)
    }

    @Test
    func convertsPointsToPixels() {
        #expect(PointPixelMeasurement.points(1).toPixels(scale: 3) == 3)
    }

    @Test
    func returnsZeroPointsForZeroScale() {
        #expect(PointPixelMeasurement.pixels(3).toPoints(scale: 0) == 0)
    }

    @Test
    func roundsPixelsWithRule() {
        let measurement: PointPixelMeasurement = .points(1.25)

        #expect(measurement.toPixels(scale: 3, roundingRule: .up) == 4)
        #expect(measurement.toPixels(scale: 3, roundingRule: .down) == 3)
    }

    @Test
    func roundsPixelsUpByDefault() {
        #expect(PointPixelMeasurement.points(1.25).toPixels(scale: 3) == 4)
    }
}
