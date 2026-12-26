//
//  UIImage.MergeHorizontally.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit) && !os(watchOS)

import UIKit

nonisolated extension UIImage {
    // Doesn't consider positioning.
    // Only used for testing purposes when `leadingImage.size` equals `trailingImage.size`.
    static func mergeHorizontally(leadingImage: UIImage, trailingImage: UIImage) -> UIImage {
        let newSize: CGSize = .init(
            width: leadingImage.size.width + trailingImage.size.width,
            height: max(leadingImage.size.height, trailingImage.size.height)
        )

        let renderer: UIGraphicsImageRenderer = .init(size: newSize)

        return renderer.image { _ in
            leadingImage.draw(
                in: CGRect(
                    origin: .zero,
                    size: leadingImage.size
                )
            )

            trailingImage.draw(
                in: CGRect(
                    origin: CGPoint(
                        x: leadingImage.size.width,
                        y: 0
                    ),
                    size: trailingImage.size
                )
            )
        }
    }
}

#endif
