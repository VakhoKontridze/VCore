//
//  UIImageCroppedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit) && !os(watchOS) // `UIImage.averageColor` doesn't work on watchOS

import Testing
import UIKit
@testable import VCore

nonisolated struct UIImageCroppedTests {
    // MARK: Tests
    @Test
    func cropsSingleColorImageToRect() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(dimension: 100),
                color: .red
            )
        )

        let croppedImage: UIImage = image.cropped(
            to: CGRect(
                origin: CGPoint(x: 25, y: 25),
                size: CGSize(dimension: 50)
            )
        )

        let croppedImageAverageColor: UIColor = try #require(croppedImage.averageColor)

        #expect(croppedImageAverageColor == UIColor.red)
    }

    @Test
    func cropsSingleColorImageToSize() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(dimension: 100),
                color: .red
            )
        )

        let croppedImage: UIImage = image.cropped(to: CGSize(dimension: 50))

        let croppedImageAverageColor: UIColor = try #require(croppedImage.averageColor)

        #expect(croppedImageAverageColor == UIColor.red)
    }

    @Test
    func cropsMultiColorImageToRect() throws {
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

        let croppedImage: UIImage = mergedImage.cropped(
            to: CGRect(
                origin: .zero,
                size: CGSize(dimension: 100)
            )
        )

        let croppedImageAverageColor: UIColor = try #require(croppedImage.averageColor)

        #expect(croppedImageAverageColor == UIColor.red)
    }

    @Test
    func cropsRotatedImageAtItsOwnScale() throws {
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

        // Scale of `1` and this orientation are what a portrait camera photo has. Leading half shows on top.
        let rotatedImage: UIImage = .init(
            cgImage: try #require(mergedImage.cgImage),
            scale: 1,
            orientation: .right
        )

        let bottomHalf: CGRect = .init(
            origin: CGPoint(x: 0, y: rotatedImage.size.height / 2),
            size: CGSize(dimension: rotatedImage.size.width)
        )

        let croppedImage: UIImage = rotatedImage.cropped(to: bottomHalf)

        let croppedImageAverageColor: UIColor = try #require(croppedImage.averageColor)

        #expect(croppedImage.size == bottomHalf.size)
        #expect(croppedImageAverageColor == UIColor.blue)
    }
}

#endif
