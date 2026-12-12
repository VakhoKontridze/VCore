//
//  CGSizeWithReversedDimensionsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGSizeWithReversedDimensionsTests {
    // MARK: Tests
    @Test
    func keepsDimensionsWhenNotReversed() {
        #expect(
            CGSize(width: 3, height: 4).withReversedDimensions(false) ==
            CGSize(width: 3, height: 4)
        )
    }

    @Test
    func swapsDimensionsWhenReversed() {
        #expect(
            CGSize(width: 3, height: 4).withReversedDimensions(true) ==
            CGSize(width: 4, height: 3)
        )
    }

    @Test
    func swapsDimensionsByDefault() {
        #expect(CGSize(width: 3, height: 4).withReversedDimensions() == CGSize(width: 4, height: 3))
    }
}
