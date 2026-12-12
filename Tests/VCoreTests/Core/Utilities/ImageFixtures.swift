//
//  ImageFixtures.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import VCore

@Uninitializable
struct ImageFixtures {
    // MARK: Fixtures
    // Every call returns a new instance, so that tests can tell images apart by identity
    static func image(dimension: CGFloat) throws -> PlatformImage {
        try #require(PlatformImage(size: CGSize(dimension: dimension), color: PlatformColor.blue))
    }

    // PNG with the exact pixel size, as drawing into an image depends on the display's scale
    static func pngData(width: Int, height: Int) throws -> Data {
        let context: CGContext = try #require(
            CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        )

        let cgImage: CGImage = try #require(context.makeImage())

        let data: NSMutableData = .init()

        let destination: CGImageDestination = try #require(
            CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)
        )

        CGImageDestinationAddImage(destination, cgImage, nil)
        try #require(CGImageDestinationFinalize(destination))

        return data as Data
    }
}
