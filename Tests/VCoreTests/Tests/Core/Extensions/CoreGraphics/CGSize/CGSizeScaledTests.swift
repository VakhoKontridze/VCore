//
//  CGSizeScaledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.09.23.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGSizeScaledTests {
    // MARK: Tests - Constant
    @Test
    func returnsSizeScaledUpWithConstant() {
        #expect(
            CGSize(width: 3, height: 4).scaledUp(withConstant: 1) ==
            CGSize(width: 4, height: 5)
        )
    }

    @Test
    func scalesSizeUpWithConstant() {
        var size: CGSize = .init(width: 3, height: 4)
        size.scaleUp(withConstant: 1)

        #expect(size == CGSize(width: 4, height: 5))
    }

    @Test
    func returnsSizeScaledDownWithConstant() {
        #expect(
            CGSize(width: 3, height: 4).scaledDown(withConstant: 1) ==
            CGSize(width: 2, height: 3)
        )
    }

    @Test
    func scalesSizeDownWithConstant() {
        var size: CGSize = .init(width: 3, height: 4)
        size.scaleDown(withConstant: 1)

        #expect(size == CGSize(width: 2, height: 3))
    }

    // MARK: Tests - Multiplier
    @Test
    func returnsSizeScaledUpWithMultiplier() {
        #expect(
            CGSize(width: 3, height: 4).scaledUp(withMultiplier: 2) ==
            CGSize(width: 6, height: 8)
        )
    }

    @Test
    func scalesSizeUpWithMultiplier() {
        var size: CGSize = .init(width: 3, height: 4)
        size.scaleUp(withMultiplier: 2)

        #expect(size == CGSize(width: 6, height: 8))
    }

    @Test
    func returnsSizeScaledDownWithMultiplier() {
        #expect(
            CGSize(width: 3, height: 4).scaledDown(withMultiplier: 2) ==
            CGSize(width: 1.5, height: 2)
        )
    }

    @Test
    func scalesSizeDownWithMultiplier() {
        var size: CGSize = .init(width: 3, height: 4)
        size.scaleDown(withMultiplier: 2)

        #expect(size == CGSize(width: 1.5, height: 2))
    }
}
