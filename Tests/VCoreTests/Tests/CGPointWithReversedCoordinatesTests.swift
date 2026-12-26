//
//  CGPointWithReversedCoordinatesTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 02.04.23.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGPointWithReversedCoordinatesTests {
    // MARK: Tests
    @Test
    func keepsCoordinatesWhenNotReversed() {
        #expect(CGPoint(x: 3, y: 4).withReversedCoordinates(false) == CGPoint(x: 3, y: 4))
    }

    @Test
    func swapsCoordinatesWhenReversed() {
        #expect(CGPoint(x: 3, y: 4).withReversedCoordinates(true) == CGPoint(x: 4, y: 3))
    }

    @Test
    func swapsCoordinatesByDefault() {
        #expect(CGPoint(x: 3, y: 4).withReversedCoordinates() == CGPoint(x: 4, y: 3))
    }
}
