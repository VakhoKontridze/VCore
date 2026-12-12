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

    // MARK: Tests - Target Content Offset
    // Items are 100 wide and 20 apart, so each comes to rest 120 after the previous one
    @Test(
        arguments: [
            // Released by the item that the drag began on
            (translationX: 0, contentOffsetX: 600, velocityX: 0, expectedOutput: 600),
            (translationX: -20, contentOffsetX: 620, velocityX: 0.3, expectedOutput: 720),
            (translationX: 20, contentOffsetX: 580, velocityX: -0.3, expectedOutput: 480),

            // Released by the next item
            (translationX: -125, contentOffsetX: 605, velocityX: 0.3, expectedOutput: 600),
            (translationX: 125, contentOffsetX: 595, velocityX: -0.3, expectedOutput: 600)
        ] as [(translationX: CGFloat, contentOffsetX: CGFloat, velocityX: CGFloat, expectedOutput: CGFloat)]
    )
    func targetsItemJudgedFromWhereDragBegan(
        translationX: CGFloat,
        contentOffsetX: CGFloat,
        velocityX: CGFloat,
        expectedOutput: CGFloat
    ) {
        let (collectionView, layout, dataSource): (
            DraggedCollectionView,
            CarouselUICollectionViewFlowLayout,
            DataSource
        ) = Self.makeCollectionView(contentOffsetX: contentOffsetX)

        collectionView.draggedGestureRecognizer.translation.x = translationX

        let output: CGPoint = withExtendedLifetime((collectionView, dataSource)) {
            layout.targetContentOffset(
                forProposedContentOffset: CGPoint(x: contentOffsetX + velocityX * 99, y: 0),
                withScrollingVelocity: CGPoint(x: velocityX, y: 0)
            )
        }

        #expect(output.x == expectedOutput)
    }

    // MARK: Tests - Index of Center Item
    @Test(
        arguments: [
            (contentOffsetX: 0, expectedOutput: 0),
            (contentOffsetX: 120, expectedOutput: 1),
            (contentOffsetX: 600, expectedOutput: 5)
        ] as [(contentOffsetX: CGFloat, expectedOutput: Int)]
    )
    func calculatesIndexOfCenterItemWithInsetWiderThanHalfAnItem(
        contentOffsetX: CGFloat,
        expectedOutput: Int
    ) {
        let (collectionView, layout, dataSource): (
            DraggedCollectionView,
            CarouselUICollectionViewFlowLayout,
            DataSource
        ) = Self.makeCollectionView(contentOffsetX: contentOffsetX)

        let output: Int = withExtendedLifetime(dataSource) {
            layout.indexOfCenterItem(inDeceleratedEndedScrollView: collectionView)
        }

        #expect(output == expectedOutput)
    }

    // MARK: Helpers
    private static func makeCollectionView(contentOffsetX: CGFloat) -> (
        collectionView: DraggedCollectionView,
        layout: CarouselUICollectionViewFlowLayout,
        dataSource: DataSource
    ) {
        let layout: CarouselUICollectionViewFlowLayout = .init(
            itemSize: CarouselUICollectionViewFlowLayoutItemSize(inset: 110, height: nil),
            spacing: 20
        )

        let dataSource: DataSource = .init()

        let collectionView: DraggedCollectionView = .init(
            frame: CGRect(
                origin: .zero,
                size: CGSize(width: 320, height: 100)
            ),
            collectionViewLayout: layout
        )

        collectionView.register(
            UICollectionViewCell.self,
            forCellWithReuseIdentifier: DataSource.reuseID
        )

        collectionView.dataSource = dataSource
        collectionView.layoutIfNeeded()
        collectionView.contentOffset.x = contentOffsetX

        return (collectionView, layout, dataSource)
    }

    // MARK: Types
    // Stands in for a touch, which a test can't send
    private final class DraggedCollectionView: UICollectionView {
        let draggedGestureRecognizer: DraggedGestureRecognizer = .init()

        override var panGestureRecognizer: UIPanGestureRecognizer { draggedGestureRecognizer }
    }

    private final class DraggedGestureRecognizer: UIPanGestureRecognizer {
        var translation: CGPoint = .zero

        override func translation(in view: UIView?) -> CGPoint { translation }
    }

    private final class DataSource: NSObject, UICollectionViewDataSource {
        // MARK: Properties
        static let reuseID: String = "cell"

        // MARK: UI Collection View Data Source
        func collectionView(
            _ collectionView: UICollectionView,
            numberOfItemsInSection section: Int
        ) -> Int {
            10
        }

        func collectionView(
            _ collectionView: UICollectionView,
            cellForItemAt indexPath: IndexPath
        ) -> UICollectionViewCell {
            collectionView.dequeueReusableCell(
                withReuseIdentifier: Self.reuseID,
                for: indexPath
            )
        }
    }
}

#endif
