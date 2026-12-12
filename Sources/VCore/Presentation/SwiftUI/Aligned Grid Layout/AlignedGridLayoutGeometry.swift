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

    private static let fitTolerance: CGFloat = 0.001 // Absorbs floating-point error, so that an exact fit doesn't wrap

    // MARK: Geometry
    func height(containerWidth: CGFloat, sizes: [CGSize]) -> CGFloat {
        rects(containerWidth: containerWidth, sizes: sizes)
            .map { $0.maxY }
            .max() ??
            0
    }

    func rects(containerWidth: CGFloat, sizes: [CGSize]) -> [CGRect] {
        var rects: [CGRect] = []
        var rowOriginY: CGFloat = 0

        for row in rows(containerWidth: containerWidth, sizes: sizes) {
            let rowHeight: CGFloat = row.map { $0.height }.max() ?? 0

            let rowWidth: CGFloat =
                row.map { $0.width }.reduce(0, +) +
                CGFloat(row.count - 1) * spacingHorizontal

            var originX: CGFloat = horizontalOffset(remainingWidth: containerWidth - rowWidth)
            for size in row {
                rects.append(
                    CGRect(
                        origin: CGPoint(
                            x: originX,
                            y: rowOriginY + verticalOffset(remainingHeight: rowHeight - size.height)
                        ),
                        size: size
                    )
                )

                originX += size.width + spacingHorizontal
            }

            rowOriginY += rowHeight + spacingVertical
        }

        return rects
    }

    private func rows(containerWidth: CGFloat, sizes: [CGSize]) -> [[CGSize]] {
        var rows: [[CGSize]] = []
        var rowWidth: CGFloat = 0

        for size in sizes {
            let extendedRowWidth: CGFloat = rowWidth + spacingHorizontal + size.width

            // A row always takes its first subview, even one wider than the container
            if
                !rows.isEmpty,
                extendedRowWidth <= containerWidth + Self.fitTolerance
            {
                rows[rows.count - 1].append(size) // Unsafe (checked above)
                rowWidth = extendedRowWidth

            } else {
                rows.append([size])
                rowWidth = size.width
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
