//
//  CarouselUICollectionViewFlowLayoutMathTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CarouselUICollectionViewFlowLayoutMathTests {
    // MARK: Tests - Target Content Offset
    @Test(arguments: Self.releases, Self.containerWidths)
    func targetsItemThatReleaseLeadsTo(
        release: Release,
        containerWidth: CGFloat
    ) {
        let carousel: Carousel = .init(containerWidth: containerWidth)

        let output: CGFloat? = carousel.targetContentOffsetX(release: release)

        #expect(output == carousel.contentOffsetX(position: CGFloat(release.expectedIndex)))
    }

    // Content offset and velocity run the other way in a right-to-left layout, while items stay symmetrical
    @Test(arguments: Self.releases, Self.containerWidths)
    func targetsMirroredItemForMirroredRelease(
        release: Release,
        containerWidth: CGFloat
    ) {
        let carousel: Carousel = .init(containerWidth: containerWidth)
        let lastIndex: Int = carousel.itemCount - 1

        let output: CGFloat? = carousel.targetContentOffsetX(
            release: Release(
                initialIndex: lastIndex - release.initialIndex,
                position: CGFloat(lastIndex) - release.position,
                velocityX: -release.velocityX,
                expectedIndex: lastIndex - release.expectedIndex
            )
        )

        #expect(output == carousel.contentOffsetX(position: CGFloat(lastIndex - release.expectedIndex)))
    }

    @Test(
        arguments: [
            (velocityX: 10, expectedIndex: 7),
            (velocityX: -10, expectedIndex: 3)
        ] as [(velocityX: CGFloat, expectedIndex: Int)]
    )
    func targetsFarthestVisibleItemOnHardFlickOverSmallItems(
        velocityX: CGFloat,
        expectedIndex: Int
    ) {
        let carousel: Carousel = .init(
            containerWidth: 320,
            itemInset: 130,
            spacing: 10,
            itemCount: 20
        )

        let output: CGFloat? = carousel.targetContentOffsetX(
            release: Release(
                initialIndex: 5,
                position: 5,
                velocityX: velocityX,
                expectedIndex: expectedIndex
            )
        )

        #expect(output == carousel.contentOffsetX(position: CGFloat(expectedIndex)))
    }

    @Test(
        arguments: [
            (velocityX: 0.5, expectedIndex: 3),
            (velocityX: -0.5, expectedIndex: 1)
        ] as [(velocityX: CGFloat, expectedIndex: Int)]
    )
    func targetsAdjacentItemThatIsNotVisibleOnFlick(
        velocityX: CGFloat,
        expectedIndex: Int
    ) {
        let carousel: Carousel = .init(
            containerWidth: 320,
            itemInset: 10,
            spacing: 40
        )

        let output: CGFloat? = carousel.targetContentOffsetX(
            release: Release(
                initialIndex: 2,
                position: 2,
                velocityX: velocityX,
                expectedIndex: expectedIndex
            )
        )

        #expect(output == carousel.contentOffsetX(position: CGFloat(expectedIndex)))
    }

    @Test
    func targetsNothingWithoutItems() {
        let output: CGFloat? = Carousel(containerWidth: 320, itemCount: 0).targetContentOffsetX(
            release: Release(
                initialIndex: 0,
                position: 0,
                velocityX: 1,
                expectedIndex: 0
            )
        )

        #expect(output == nil)
    }

    // MARK: Tests - Index of Center Item
    @Test(
        arguments: [
            (contentOffsetX: -100, expectedOutput: 0),
            (contentOffsetX: 0, expectedOutput: 0),
            (contentOffsetX: 59, expectedOutput: 0),
            (contentOffsetX: 60, expectedOutput: 1),
            (contentOffsetX: 120, expectedOutput: 1),
            (contentOffsetX: 179, expectedOutput: 1),
            (contentOffsetX: 180, expectedOutput: 2)
        ] as [(contentOffsetX: CGFloat, expectedOutput: Int)],
        [0, 40, 60, 110] as [CGFloat]
    )
    func calculatesIndexOfCenterItem(
        input: (contentOffsetX: CGFloat, expectedOutput: Int),
        sectionInset: CGFloat
    ) {
        let math: CarouselUICollectionViewFlowLayoutMath = .init(containerWidth: 100 + 2 * sectionInset)

        let output: Int = math.indexOfCenterItem(
            itemWidth: 100,
            spacing: 20,
            sectionInsetLeft: sectionInset,
            contentOffsetX: input.contentOffsetX
        )

        #expect(output == input.expectedOutput)
    }

    // MARK: Fixtures
    private static let containerWidths: [CGFloat] = [393, 1_024]

    private static let releases: [Release] = [
        // A light flick
        Release(initialIndex: 0, position: 0.2, velocityX: 1, expectedIndex: 1),
        Release(initialIndex: 2, position: 2.2, velocityX: 0.5, expectedIndex: 3),
        Release(initialIndex: 2, position: 1.8, velocityX: -0.5, expectedIndex: 1),

        // A flick past the first and last item
        Release(initialIndex: 0, position: -0.1, velocityX: -1, expectedIndex: 0),
        Release(initialIndex: 4, position: 4.1, velocityX: 1, expectedIndex: 4),

        // No velocity, or next to none
        Release(initialIndex: 1, position: 1.4, velocityX: 0, expectedIndex: 1),
        Release(initialIndex: 1, position: 1.6, velocityX: 0, expectedIndex: 2),
        Release(initialIndex: 1, position: 1.2, velocityX: 0.1, expectedIndex: 1),

        // A drag past halfway, then a light flick the same way
        Release(initialIndex: 0, position: 0.7, velocityX: 0.5, expectedIndex: 1),
        Release(initialIndex: 0, position: 1, velocityX: 0.5, expectedIndex: 1),
        Release(initialIndex: 0, position: 1.05, velocityX: 0.5, expectedIndex: 1),

        // A drag past halfway, then a light flick back
        Release(initialIndex: 0, position: 0.8, velocityX: -0.5, expectedIndex: 0),
        Release(initialIndex: 0, position: 1, velocityX: -0.5, expectedIndex: 0),
        Release(initialIndex: 0, position: 1.3, velocityX: -0.5, expectedIndex: 1),

        // A hard flick
        Release(initialIndex: 1, position: 1.3, velocityX: 8, expectedIndex: 2),
        Release(initialIndex: 1, position: 0.7, velocityX: -8, expectedIndex: 0)
    ]

    // MARK: Types
    // Positions are in items, so that `1.5` is halfway between the second and the third
    nonisolated struct Release {
        let initialIndex: Int
        let position: CGFloat
        let velocityX: CGFloat
        let expectedIndex: Int
    }

    nonisolated private struct Carousel {
        // MARK: Properties
        let containerWidth: CGFloat
        var itemInset: CGFloat = 40
        var spacing: CGFloat = 20
        var itemCount: Int = 5

        private var itemWidth: CGFloat { containerWidth - 2 * itemInset }

        // MARK: Content Offset
        func contentOffsetX(position: CGFloat) -> CGFloat {
            position * (itemWidth + spacing)
        }

        func targetContentOffsetX(release: Release) -> CGFloat? {
            let contentOffsetX: CGFloat = contentOffsetX(position: release.position)

            let itemCenterXs: [CGFloat] = (0..<itemCount).map { self.contentOffsetX(position: CGFloat($0)) + containerWidth / 2 }

            return CarouselUICollectionViewFlowLayoutMath(containerWidth: containerWidth).targetContentOffsetX(
                initialContentOffsetX: self.contentOffsetX(position: CGFloat(release.initialIndex)),
                contentOffsetX: contentOffsetX,
                proposedContentOffsetX: contentOffsetX + release.velocityX * 99, // How far UIKit's `fast` deceleration carries a flick
                velocityX: release.velocityX,

                itemCenterXs: itemCenterXs,
                visibleItemCenterXs: itemCenterXs.filter { centerX in
                    centerX + itemWidth / 2 > contentOffsetX &&
                    centerX - itemWidth / 2 < contentOffsetX + containerWidth
                }
            )
        }
    }
}
