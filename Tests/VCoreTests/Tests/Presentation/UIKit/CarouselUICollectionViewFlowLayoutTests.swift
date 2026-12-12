//
//  CarouselUICollectionViewFlowLayoutTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

#if canImport(UIKit) && !os(watchOS)

import Testing
import UIKit
@testable import VCore

struct CarouselUICollectionViewFlowLayoutTests {
    // MARK: Tests - Item Size
    @Test(
        arguments: [
            (
                inset: CGFloat(40),
                height: Optional(CGFloat(60)),
                containerSize: CGSize(width: 320, height: 100),
                expectedOutput: CGSize(width: 240, height: 60)
            ),
            (
                inset: CGFloat(40),
                height: nil,
                containerSize: CGSize(width: 320, height: 100),
                expectedOutput: CGSize(width: 240, height: 100)
            ),
            (
                inset: CGFloat(0),
                height: nil,
                containerSize: CGSize(width: 320, height: 100),
                expectedOutput: CGSize(width: 320, height: 100)
            )
        ]
    )
    func calculatesItemSize(
        inset: CGFloat,
        height: CGFloat?,
        containerSize: CGSize,
        expectedOutput: CGSize
    ) {
        let itemSize: CarouselUICollectionViewFlowLayoutItemSize = .init(
            inset: inset,
            height: height
        )

        #expect(itemSize.size(containerSize: containerSize) == expectedOutput)
    }

    // MARK: Tests - Index of Center Item
    @Test(
        arguments: [
            (
                contentOffsetX: CGFloat(0),
                expectedOutput: 0
            ),
            (
                contentOffsetX: CGFloat(59),
                expectedOutput: 0
            ),
            (
                contentOffsetX: CGFloat(60),
                expectedOutput: 1
            ),
            (
                contentOffsetX: CGFloat(120),
                expectedOutput: 1
            ),
            (
                contentOffsetX: CGFloat(179),
                expectedOutput: 1
            ),
            (
                contentOffsetX: CGFloat(180),
                expectedOutput: 2
            ),
            (
                contentOffsetX: CGFloat(-100),
                expectedOutput: 0
            )
        ]
    )
    func calculatesIndexOfCenterItem(
        contentOffsetX: CGFloat,
        expectedOutput: Int
    ) {
        let output: Int = CarouselUICollectionViewFlowLayout.indexOfCenterItem(
            contentOffsetX: contentOffsetX,
            itemWidth: 100,
            spacing: 20,
            sectionInsetLeft: 0
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                contentOffsetX: CGFloat(0),
                expectedOutput: 0
            ),
            (
                contentOffsetX: CGFloat(120),
                expectedOutput: 1
            ),
            (
                contentOffsetX: CGFloat(240),
                expectedOutput: 2
            )
        ]
    )
    func calculatesIndexOfCenterItemAtRest(
        contentOffsetX: CGFloat,
        expectedOutput: Int
    ) {
        let output: Int = CarouselUICollectionViewFlowLayout.indexOfCenterItem(
            contentOffsetX: contentOffsetX,
            itemWidth: 100,
            spacing: 20,
            sectionInsetLeft: 40
        )

        #expect(output == expectedOutput)
    }
}

#endif
