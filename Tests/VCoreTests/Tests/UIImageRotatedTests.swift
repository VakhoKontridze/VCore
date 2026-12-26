//
//  UIImageRotatedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit) && !os(watchOS) // `UIImage.averageColor` doesn't work on watchOS

import Testing
import UIKit
@testable import VCore

nonisolated struct UIImageRotatedTests {
    // MARK: Tests
    @Test
    func rotatesImageByAngle() throws {
        let image1: UIImage = try #require(
            UIImage(
                size: CGSize(dimension: 100),
                color: .red
            )
        )

        let image2: UIImage = try #require(
            UIImage(
                size: CGSize(dimension: 100),
                color: .blue
            )
        )

        let mergedImage: UIImage = .mergeHorizontally(leadingImage: image1, trailingImage: image2)

        let rotatedImage: UIImage = try #require(
            mergedImage.rotated(
                by: Measurement(value: 90, unit: .degrees)
            )
        )

        let croppedImage: UIImage = rotatedImage.cropped(
            to: CGRect(
                origin: .zero,
                size: CGSize(dimension: 100)
            )
        )

        let croppedImageAverageColor: UIColor = try #require(croppedImage.averageColor)

        #expect(croppedImageAverageColor == UIColor.red)
    }
}

#endif
