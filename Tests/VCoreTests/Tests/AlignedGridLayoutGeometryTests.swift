//
//  AlignedGridLayoutGeometryTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VCore

nonisolated struct AlignedGridLayoutGeometryTests {
    // MARK: Tests - Horizontal Alignment
    @Test(
        arguments: [
            (
                horizontalAlignment: HorizontalAlignment.leading,
                expectedOutput: [
                    Self.rect(x: 0, y: 0, width: 10, height: 10),
                    Self.rect(x: 15, y: 0, width: 20, height: 10)
                ]
            ),
            (
                horizontalAlignment: HorizontalAlignment.center,
                expectedOutput: [
                    Self.rect(x: 32.5, y: 0, width: 10, height: 10),
                    Self.rect(x: 47.5, y: 0, width: 20, height: 10)
                ]
            ),
            (
                horizontalAlignment: HorizontalAlignment.trailing,
                expectedOutput: [
                    Self.rect(x: 65, y: 0, width: 10, height: 10),
                    Self.rect(x: 80, y: 0, width: 20, height: 10)
                ]
            )
        ]
    )
    func alignsRowHorizontally(
        horizontalAlignment: HorizontalAlignment,
        expectedOutput: [CGRect]
    ) {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(horizontalAlignment: horizontalAlignment)

        let output: [CGRect] = geometry.rects(
            containerWidth: 100,
            items: [
                Self.item(width: 10, height: 10),
                Self.item(width: 20, height: 10)
            ]
        )

        #expect(output == expectedOutput)
    }

    @Test
    func alignsEveryRowOnItsOwn() {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(horizontalAlignment: .trailing)

        let output: [CGRect] = geometry.rects(
            containerWidth: 60,
            items: [
                Self.item(width: 20, height: 10),
                Self.item(width: 20, height: 10),
                Self.item(width: 20, height: 10)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: 15, y: 0, width: 20, height: 10),
            Self.rect(x: 40, y: 0, width: 20, height: 10),
            Self.rect(x: 40, y: 15, width: 20, height: 10)
        ]

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Vertical Alignment
    @Test(
        arguments: [
            (
                verticalAlignment: VerticalAlignment.top,
                expectedOutput: [
                    Self.rect(x: 0, y: 0, width: 10, height: 10),
                    Self.rect(x: 15, y: 0, width: 10, height: 30)
                ]
            ),
            (
                verticalAlignment: VerticalAlignment.center,
                expectedOutput: [
                    Self.rect(x: 0, y: 10, width: 10, height: 10),
                    Self.rect(x: 15, y: 0, width: 10, height: 30)
                ]
            ),
            (
                verticalAlignment: VerticalAlignment.bottom,
                expectedOutput: [
                    Self.rect(x: 0, y: 20, width: 10, height: 10),
                    Self.rect(x: 15, y: 0, width: 10, height: 30)
                ]
            )
        ]
    )
    func alignsRowVertically(
        verticalAlignment: VerticalAlignment,
        expectedOutput: [CGRect]
    ) {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(verticalAlignment: verticalAlignment)

        let output: [CGRect] = geometry.rects(
            containerWidth: 100,
            items: [
                Self.item(width: 10, height: 10),
                Self.item(width: 10, height: 30)
            ]
        )

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Wrapping
    @Test(
        arguments: [
            (containerWidth: 24, expectedOriginYs: [0, 15]),
            (containerWidth: 25, expectedOriginYs: [0, 0]),
            (containerWidth: 29, expectedOriginYs: [0, 0]),
            (containerWidth: 30, expectedOriginYs: [0, 0])
        ] as [(containerWidth: CGFloat, expectedOriginYs: [CGFloat])]
    )
    func wrapsOnlySubviewThatDoesNotFit(
        containerWidth: CGFloat,
        expectedOriginYs: [CGFloat]
    ) {
        let output: [CGRect] = Self.makeGeometry().rects(
            containerWidth: containerWidth,
            items: [
                Self.item(width: 10, height: 10),
                Self.item(width: 10, height: 10)
            ]
        )

        #expect(output.map { $0.origin.y } == expectedOriginYs)
    }

    @Test
    func keepsRowThatExceedsContainerOnlyByFloatingPointError() {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(spacingHorizontal: 0)

        // `0.1 + 0.2` is greater than `0.3`
        let output: [CGRect] = geometry.rects(
            containerWidth: 0.3,
            items: [
                Self.item(width: 0.1, height: 10),
                Self.item(width: 0.2, height: 10)
            ]
        )

        #expect(output.map { $0.origin.y } == [0, 0])
    }

    @Test
    func placesFirstSubviewOnFirstRowWhenItIsNearlyAsWideAsContainer() {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(spacingHorizontal: 15)

        let output: [CGRect] = geometry.rects(
            containerWidth: 40,
            items: [
                Self.item(width: 28, height: 10)
            ]
        )

        #expect(output == [Self.rect(x: 0, y: 0, width: 28, height: 10)])
    }

    @Test
    func wrapsToNewRowBelowTallestItemOfPreviousRow() {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(spacingVertical: 7)

        let output: [CGRect] = geometry.rects(
            containerWidth: 60,
            items: [
                Self.item(width: 20, height: 10),
                Self.item(width: 20, height: 30),
                Self.item(width: 20, height: 50)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: 0, y: 0, width: 20, height: 10),
            Self.rect(x: 25, y: 0, width: 20, height: 30),
            Self.rect(x: 0, y: 37, width: 20, height: 50)
        ]

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (horizontalAlignment: .leading, expectedOriginX: 0),
            (horizontalAlignment: .center, expectedOriginX: -10),
            (horizontalAlignment: .trailing, expectedOriginX: -20)
        ] as [(horizontalAlignment: HorizontalAlignment, expectedOriginX: CGFloat)]
    )
    func overflowsContainerWithItemThatIgnoresItsWidth(
        horizontalAlignment: HorizontalAlignment,
        expectedOriginX: CGFloat
    ) {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(horizontalAlignment: horizontalAlignment)

        let output: [CGRect] = geometry.rects(
            containerWidth: 40,
            items: [
                AlignedGridLayoutItem(maxWidth: 40, measure: { _ in CGSize(width: 60, height: 10) }),
                Self.item(width: 40, height: 10)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: expectedOriginX, y: 0, width: 60, height: 10),
            Self.rect(x: 0, y: 15, width: 40, height: 10)
        ]

        #expect(output == expectedOutput)
    }

    @Test
    func returnsNoRectsForNoItems() {
        let output: [CGRect] = Self.makeGeometry().rects(
            containerWidth: 100,
            items: []
        )

        #expect(output.isEmpty)
    }

    // MARK: Tests - Capped Item
    @Test(
        arguments: [
            (horizontalAlignment: .leading, expectedOriginX: 0),
            (horizontalAlignment: .center, expectedOriginX: 35),
            (horizontalAlignment: .trailing, expectedOriginX: 70)
        ] as [(horizontalAlignment: HorizontalAlignment, expectedOriginX: CGFloat)]
    )
    func keepsCappedItemOnItsOwnRowEvenWhenItLeavesRoomForOthers(
        horizontalAlignment: HorizontalAlignment,
        expectedOriginX: CGFloat
    ) {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(horizontalAlignment: horizontalAlignment)

        let output: [CGRect] = geometry.rects(
            containerWidth: 100,
            items: [
                Self.item(width: 30, height: 10),
                Self.cappedItem(width: 30, height: 40),
                Self.item(width: 30, height: 10)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: expectedOriginX, y: 0, width: 30, height: 10),
            Self.rect(x: expectedOriginX, y: 15, width: 30, height: 40),
            Self.rect(x: expectedOriginX, y: 60, width: 30, height: 10)
        ]

        #expect(output == expectedOutput)
    }

    @Test
    func keepsConsecutiveCappedItemsOnRowsOfTheirOwn() {
        let output: [CGRect] = Self.makeGeometry().rects(
            containerWidth: 100,
            items: [
                Self.cappedItem(width: 30, height: 40),
                Self.cappedItem(width: 30, height: 20)
            ]
        )

        #expect(output.map { $0.origin.y } == [0, 45])
    }

    @Test
    func calculatesHeightFromWrappedHeightOfCappedItem() {
        let output: CGFloat = Self.makeGeometry().height(
            containerWidth: 100,
            items: [
                Self.item(width: 30, height: 10),
                Self.cappedItem(width: 30, height: 40)
            ]
        )

        #expect(output == 55)
    }

    // MARK: Tests - Height
    @Test(
        arguments: [
            VerticalAlignment.top,
            VerticalAlignment.center,
            VerticalAlignment.bottom
        ]
    )
    func calculatesHeightFromTallestItemOfLastRow(verticalAlignment: VerticalAlignment) {
        let geometry: AlignedGridLayoutGeometry = Self.makeGeometry(verticalAlignment: verticalAlignment)

        let output: CGFloat = geometry.height(
            containerWidth: 40,
            items: [
                Self.item(width: 40, height: 10),
                Self.item(width: 10, height: 30),
                Self.item(width: 10, height: 10)
            ]
        )

        #expect(output == 45)
    }

    @Test
    func calculatesNoHeightForNoItems() {
        let output: CGFloat = Self.makeGeometry().height(
            containerWidth: 100,
            items: []
        )

        #expect(output == 0)
    }

    // MARK: Helpers
    private static func makeGeometry(
        horizontalAlignment: HorizontalAlignment = .leading,
        verticalAlignment: VerticalAlignment = .top,
        spacingHorizontal: CGFloat = 5,
        spacingVertical: CGFloat = 5
    ) -> AlignedGridLayoutGeometry {
        .init(
            horizontalAlignment: horizontalAlignment,
            verticalAlignment: verticalAlignment,
            spacingHorizontal: spacingHorizontal,
            spacingVertical: spacingVertical
        )
    }

    // MARK: Fixtures
    private static func item(width: CGFloat, height: CGFloat) -> AlignedGridLayoutItem {
        .init(
            maxWidth: nil,
            measure: { _ in
                CGSize(
                    width: width,
                    height: height
                )
            }
        )
    }

    private static func cappedItem(width: CGFloat, height: CGFloat) -> AlignedGridLayoutItem {
        .init(
            maxWidth: 100,
            measure: { proposal in
                if proposal == .unspecified {
                    CGSize(
                        width: 200,
                        height: 10
                    )

                } else {
                    CGSize(
                        width: width,
                        height: height
                    )
                }
            }
        )
    }

    private static func rect(
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        height: CGFloat
    ) -> CGRect {
        .init(
            origin: CGPoint(
                x: x,
                y: y
            ),
            size: CGSize(
                width: width,
                height: height
            )
        )
    }
}
