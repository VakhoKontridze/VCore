//
//  AlignedGridLayoutGeometry.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import OSLog
import SwiftUI

nonisolated struct AlignedGridLayoutGeometry {
    // MARK: Properties
    let horizontalAlignment: HorizontalAlignment
    let verticalAlignment: VerticalAlignment

    let spacingHorizontal: CGFloat
    let spacingVertical: CGFloat

    static let fitTolerance: CGFloat = 0.001 // Absorbs floating-point error, so that an exact fit doesn't wrap

    // MARK: Geometry
    func height(containerWidth: CGFloat, items: [AlignedGridLayoutItem]) -> CGFloat {
        rects(containerWidth: containerWidth, items: items)
            .map { $0.maxY }
            .max() ??
            0
    }

    func rects(containerWidth: CGFloat, items: [AlignedGridLayoutItem]) -> [CGRect] {
        var rects: [CGRect] = []
        var rowOriginY: CGFloat = 0

        for row in rows(containerWidth: containerWidth, items: items) {
            let rowHeight: CGFloat = row.map { $0.size.height }.max() ?? 0

            let rowWidth: CGFloat =
                row.map { $0.size.width }.reduce(0, +) +
                CGFloat(row.count - 1) * spacingHorizontal

            var originX: CGFloat = horizontalOffset(remainingWidth: containerWidth - rowWidth)
            for item in row {
                rects.append(
                    CGRect(
                        origin: CGPoint(
                            x: originX,
                            y: rowOriginY + verticalOffset(remainingHeight: rowHeight - item.size.height)
                        ),
                        size: item.size
                    )
                )

                originX += item.size.width + spacingHorizontal
            }

            rowOriginY += rowHeight + spacingVertical
        }

        return rects
    }

    private func rows(
        containerWidth: CGFloat,
        items: [AlignedGridLayoutItem]
    ) -> [[AlignedGridLayoutItem]] {
        var rows: [[AlignedGridLayoutItem]] = []
        var rowWidth: CGFloat = 0

        for item in items {
            let extendedRowWidth: CGFloat = rowWidth + spacingHorizontal + item.size.width

            // A row always takes its first item, even one wider than the container.
            // A capped item shares its row with no other, even when its wrapped text leaves room for one.
            if
                let previousItem: AlignedGridLayoutItem = rows.last?.last,
                !previousItem.isCapped,
                !item.isCapped,
                extendedRowWidth <= containerWidth + Self.fitTolerance
            {
                rows[rows.count - 1].append(item) // Unsafe (checked above)
                rowWidth = extendedRowWidth

            } else {
                rows.append([item])
                rowWidth = item.size.width
            }
        }

        return rows
    }

    private func horizontalOffset(remainingWidth: CGFloat) -> CGFloat {
        switch horizontalAlignment {
        case .leading: return 0
        case .center: return remainingWidth / 2
        case .trailing: return remainingWidth
        default:
            Logger.default.error("Unhandled 'HorizontalAlignment' '\(String(describing: horizontalAlignment))' in 'AlignedGridLayout'")
            return remainingWidth / 2
        }
    }

    private func verticalOffset(remainingHeight: CGFloat) -> CGFloat {
        switch verticalAlignment {
        case .top: return 0
        case .center: return remainingHeight / 2
        case .bottom: return remainingHeight
        default:
            Logger.default.error("Unhandled 'VerticalAlignment' '\(String(describing: verticalAlignment))' in 'AlignedGridLayout'")
            return remainingHeight / 2
        }
    }
}
