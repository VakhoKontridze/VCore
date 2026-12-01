//
//  CGSizeMinAndMaxDimensionsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.09.23.
//

import CoreGraphics
import Testing
@testable import VCore

@Suite
nonisolated struct CGSizeMinMaxDimensionsTests {
    @Test
    func testMin() {
        #expect(CGSize(width: 3, height: 4).minDimension() == 3)
    }

    @Test
    func testMax() {
        #expect(CGSize(width: 3, height: 4).maxDimension() == 4)
    }
}
