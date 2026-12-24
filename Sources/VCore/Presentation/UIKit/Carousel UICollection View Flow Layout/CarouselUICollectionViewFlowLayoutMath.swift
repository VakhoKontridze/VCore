//
//  CarouselUICollectionViewFlowLayoutMath.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import CoreGraphics

nonisolated struct CarouselUICollectionViewFlowLayoutMath {
    // MARK: Properties
    let containerWidth: CGFloat

    private static let minimumFlickVelocity: CGFloat = 0.2 // Points per millisecond, as UIKit reports velocity

    // MARK: Content Offset
    // Rests at the visible item closest to the proposed offset, which is where the scroll would stop on its own,
    // and so already covers the velocity. A flick too light to leave an item that way moves by one item instead.
    func targetContentOffsetX(
        initialContentOffsetX: CGFloat,
        contentOffsetX: CGFloat,
        proposedContentOffsetX: CGFloat,
        velocityX: CGFloat,

        itemCenterXs: [CGFloat],
        visibleItemCenterXs: [CGFloat]
    ) -> CGFloat? {
        guard
            let initialItemCenterX: CGFloat = closestItemCenterX(
                contentOffsetX: initialContentOffsetX,
                itemCenterXs: itemCenterXs
            ),
            let closestItemCenterX: CGFloat = closestItemCenterX(
                contentOffsetX: proposedContentOffsetX,
                itemCenterXs: visibleItemCenterXs
            )
        else {
            return nil
        }

        let targetItemCenterX: CGFloat = {
            if
                isLeftByFlick(
                    itemCenterX: closestItemCenterX,
                    initialItemCenterX: initialItemCenterX,
                    contentOffsetX: contentOffsetX,
                    velocityX: velocityX
                )
            {
                adjacentItemCenterX(
                    itemCenterX: closestItemCenterX,
                    velocityX: velocityX,
                    itemCenterXs: itemCenterXs
                ) ??
                closestItemCenterX

            } else {
                closestItemCenterX
            }
        }()

        return floor(targetItemCenterX - containerWidth / 2)
    }

    // Judged by the item that the drag began on, so that a drag that already reached the next item doesn't skip it.
    // A flick against the drag leaves the item that the drag was heading to.
    private func isLeftByFlick(
        itemCenterX: CGFloat,
        initialItemCenterX: CGFloat,
        contentOffsetX: CGFloat,
        velocityX: CGFloat
    ) -> Bool {
        guard abs(velocityX) >= Self.minimumFlickVelocity else { return false }

        if itemCenterX == initialItemCenterX { return true }

        let centerX: CGFloat = contentOffsetX + containerWidth / 2

        if velocityX > 0 {
            return itemCenterX < initialItemCenterX && itemCenterX <= centerX
        } else {
            return itemCenterX > initialItemCenterX && itemCenterX >= centerX
        }
    }

    private func closestItemCenterX(contentOffsetX: CGFloat, itemCenterXs: [CGFloat]) -> CGFloat? {
        let centerX: CGFloat = contentOffsetX + containerWidth / 2

        return itemCenterXs.min { abs($0 - centerX) < abs($1 - centerX) }
    }

    private func adjacentItemCenterX(
        itemCenterX: CGFloat,
        velocityX: CGFloat,
        itemCenterXs: [CGFloat]
    ) -> CGFloat? {
        if velocityX > 0 {
            itemCenterXs.filter { $0 > itemCenterX }.min()
        } else {
            itemCenterXs.filter { $0 < itemCenterX }.max()
        }
    }

    // MARK: Index
    func indexOfCenterItem(
        itemWidth: CGFloat,
        spacing: CGFloat,
        sectionInsetLeft: CGFloat,
        contentOffsetX: CGFloat
    ) -> Int {
        let centerX: CGFloat = contentOffsetX + containerWidth / 2
        let firstItemCenterX: CGFloat = sectionInsetLeft + itemWidth / 2
        let stride: CGFloat = itemWidth + spacing

        return max(
            0,
            Int(floor((centerX - firstItemCenterX) / stride + 0.5)) // Unsafe (intentional)
        )
    }
}
