//
//  CGSizeMinAndMaxDimensionsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.09.23.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGSizeMinAndMaxDimensionsTests {
    // MARK: Tests
    @Test
    func readsMinDimension() {
        #expect(CGSize(width: 3, height: 4).minDimension() == 3)
    }

    @Test
    func readsMaxDimension() {
        #expect(CGSize(width: 3, height: 4).maxDimension() == 4)
    }
}
