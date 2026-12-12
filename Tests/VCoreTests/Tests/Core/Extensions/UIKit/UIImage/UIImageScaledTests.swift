//
//  UIImageScaledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit)

import Testing
import UIKit
@testable import VCore

nonisolated struct UIImageScaledTests {
    // MARK: Tests
    @Test
    func scalesImageToWidth() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 100, height: 200),
                color: .red
            )
        )

        let scaledDownImage: UIImage = try #require(image.scaled(toWidth: 50))
        #expect(scaledDownImage.size == CGSize(width: 50, height: 100))

        let scaledUpImage: UIImage = try #require(image.scaled(toWidth: 200))
        #expect(scaledUpImage.size == CGSize(width: 200, height: 400))
    }

    @Test
    func scalesImageToHeight() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 200, height: 100),
                color: .red
            )
        )

        let scaledDownImage: UIImage = try #require(image.scaled(toHeight: 50))
        #expect(scaledDownImage.size == CGSize(width: 100, height: 50))

        let scaledUpImage: UIImage = try #require(image.scaled(toHeight: 200))
        #expect(scaledUpImage.size == CGSize(width: 400, height: 200))
    }

    @Test
    func scalesImageDownToWidthWithoutEnlarging() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 100, height: 200),
                color: .red
            )
        )

        let scaledImage: UIImage = try #require(image.scaledDown(toWidth: 100))
        #expect(scaledImage.size == CGSize(width: 100, height: 200))

        let scaledDownImage: UIImage = try #require(image.scaledDown(toWidth: 50))
        #expect(scaledDownImage.size == CGSize(width: 50, height: 100))
    }

    @Test
    func scalesImageDownToHeightWithoutEnlarging() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 200, height: 100),
                color: .red
            )
        )

        let scaledImage: UIImage = try #require(image.scaledDown(toHeight: 100))
        #expect(scaledImage.size == CGSize(width: 200, height: 100))

        let scaledDownImage: UIImage = try #require(image.scaledDown(toHeight: 50))
        #expect(scaledDownImage.size == CGSize(width: 100, height: 50))
    }

    @Test
    func scalesImageDownToMinDimensionWhenWidthIsSmaller() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 100, height: 200),
                color: .red
            )
        )

        let scaledImage: UIImage = try #require(image.scaledDown(toMinDimension: 50))
        #expect(scaledImage.size == CGSize(width: 50, height: 100))
    }

    @Test
    func scalesImageDownToMinDimensionWhenHeightIsSmaller() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 200, height: 100),
                color: .red
            )
        )

        let scaledImage: UIImage = try #require(image.scaledDown(toMinDimension: 50))
        #expect(scaledImage.size == CGSize(width: 100, height: 50))
    }

    @Test
    func scalesImageDownToMaxDimensionWhenHeightIsLarger() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 100, height: 200),
                color: .red
            )
        )

        let scaledImage: UIImage = try #require(image.scaledDown(toMaxDimension: 50))
        #expect(scaledImage.size == CGSize(width: 25, height: 50))
    }

    @Test
    func scalesImageDownToMaxDimensionWhenWidthIsLarger() throws {
        let image: UIImage = try #require(
            UIImage(
                size: CGSize(width: 200, height: 100),
                color: .red
            )
        )

        let scaledImage: UIImage = try #require(image.scaledDown(toMaxDimension: 50))
        #expect(scaledImage.size == CGSize(width: 50, height: 25))
    }
}

#endif
