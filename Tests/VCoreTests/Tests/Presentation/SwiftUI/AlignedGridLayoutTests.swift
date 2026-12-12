//
//  AlignedGridLayoutTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VCore

struct AlignedGridLayoutTests {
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
        let layout: AlignedGridLayout = .init(
            horizontalAlignment: horizontalAlignment,
            verticalAlignment: .top,
            spacing: 5
        )

        let output: [CGRect] = layout.calculateRects(
            boundOrigin: .zero,
            boundWidth: 100,
            sizes: [
                CGSize(width: 10, height: 10),
                CGSize(width: 20, height: 10)
            ]
        )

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
        let layout: AlignedGridLayout = .init(
            horizontalAlignment: .leading,
            verticalAlignment: verticalAlignment,
            spacing: 5
        )

        let output: [CGRect] = layout.calculateRects(
            boundOrigin: .zero,
            boundWidth: 100,
            sizes: [
                CGSize(width: 10, height: 10),
                CGSize(width: 10, height: 30)
            ]
        )

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Wrapping
    @Test
    func wrapsToNewRowBelowTallestItemOfPreviousRow() {
        let layout: AlignedGridLayout = .init(
            horizontalAlignment: .leading,
            verticalAlignment: .top,
            spacingHorizontal: 5,
            spacingVertical: 7
        )

        let output: [CGRect] = layout.calculateRects(
            boundOrigin: .zero,
            boundWidth: 60,
            sizes: [
                CGSize(width: 20, height: 10),
                CGSize(width: 20, height: 30),
                CGSize(width: 20, height: 10)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: 0, y: 0, width: 20, height: 10),
            Self.rect(x: 25, y: 0, width: 20, height: 30),
            Self.rect(x: 0, y: 37, width: 20, height: 10)
        ]

        #expect(output == expectedOutput)
    }

    @Test
    func alignsEveryRowOnItsOwn() {
        let layout: AlignedGridLayout = .init(
            horizontalAlignment: .trailing,
            verticalAlignment: .top,
            spacing: 5
        )

        let output: [CGRect] = layout.calculateRects(
            boundOrigin: .zero,
            boundWidth: 60,
            sizes: [
                CGSize(width: 20, height: 10),
                CGSize(width: 20, height: 10),
                CGSize(width: 20, height: 10)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: 15, y: 0, width: 20, height: 10),
            Self.rect(x: 40, y: 0, width: 20, height: 10),
            Self.rect(x: 40, y: 15, width: 20, height: 10)
        ]

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Bounds
    @Test
    func offsetsRectsByBoundOrigin() {
        let layout: AlignedGridLayout = .init(
            horizontalAlignment: .leading,
            verticalAlignment: .top,
            spacing: 5
        )

        let output: [CGRect] = layout.calculateRects(
            boundOrigin: CGPoint(x: 10, y: 20),
            boundWidth: 100,
            sizes: [
                CGSize(width: 10, height: 10),
                CGSize(width: 20, height: 10)
            ]
        )

        let expectedOutput: [CGRect] = [
            Self.rect(x: 10, y: 20, width: 10, height: 10),
            Self.rect(x: 25, y: 20, width: 20, height: 10)
        ]

        #expect(output == expectedOutput)
    }

    @Test
    func returnsNoRectsForNoSizes() {
        let layout: AlignedGridLayout = .init(
            horizontalAlignment: .center,
            spacing: 5
        )

        let output: [CGRect] = layout.calculateRects(
            boundOrigin: .zero,
            boundWidth: 100,
            sizes: []
        )

        #expect(output.isEmpty)
    }

    // MARK: Fixtures
    nonisolated private static func rect(
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        height: CGFloat
    ) -> CGRect {
        .init(
            origin: CGPoint(x: x, y: y),
            size: CGSize(width: width, height: height)
        )
    }
}
