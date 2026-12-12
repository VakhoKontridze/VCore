//
//  AlignedGridLayoutItemTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 13.12.26.
//

import SwiftUI
import Testing
@testable import VCore

nonisolated struct AlignedGridLayoutItemTests {
    // MARK: Tests - Capped
    @Test
    func proposesMaxWidthToWiderItem() {
        let item: AlignedGridLayoutItem = .init(maxWidth: 40, measure: Self.measureText)

        #expect(item.isCapped)
        #expect(item.proposal == ProposedViewSize(width: 40, height: nil))
    }

    @Test
    func takesSizeMeasuredWithTheProposalItIsPlacedWith() {
        let item: AlignedGridLayoutItem = .init(maxWidth: 40, measure: Self.measureText)

        #expect(item.size == CGSize(width: 40, height: 30))
        #expect(item.size == Self.measureText(proposal: item.proposal))
    }

    // MARK: Tests - Not Capped
    @Test(
        arguments: [
            nil,
            CGFloat.infinity,
            0,
            -40,
            200,
            100,
            99.9995 // Exceeded only by floating-point error
        ] as [CGFloat?]
    )
    func keepsIdealSizeOfItemThatFitsOrHasNoPositiveFiniteMaxWidth(maxWidth: CGFloat?) {
        let item: AlignedGridLayoutItem = .init(maxWidth: maxWidth, measure: Self.measureText)

        #expect(!item.isCapped)
        #expect(item.size == CGSize(width: 100, height: 10))
        #expect(item.proposal == ProposedViewSize(width: 100, height: 10))
    }

    // MARK: Fixtures
    // 100 points long on one line, and as wide as it's allowed once it wraps
    private static func measureText(proposal: ProposedViewSize) -> CGSize {
        let width: CGFloat = min(proposal.width ?? 100, 100)

        return CGSize(
            width: width,
            height: (100 / width).rounded(.up) * 10
        )
    }
}
