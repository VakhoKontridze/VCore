//
//  UIImage+AverageColor.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit) && !os(watchOS)

public import UIKit

nonisolated extension UIImage {
    /// Returns average `UIColor`.
    ///
    ///     let color: UIColor? = UIImage(named: "Image")?.averageColor
    ///
    public var averageColor: UIColor? {
        guard
            let ciImage: CIImage = .init(image: self)
        else {
            return nil
        }

        let vector: CIVector = .init(
            x: ciImage.extent.origin.x,
            y: ciImage.extent.origin.y,
            z: ciImage.extent.size.width,
            w: ciImage.extent.size.height
        )

        guard
            let filter: CIFilter = .init(
                name: "CIAreaAverage",
                parameters: [
                    kCIInputImageKey: ciImage,
                    kCIInputExtentKey: vector
                ]
            ),
            let outputImage: CIImage = filter.outputImage
        else {
            return nil
        }

        var bitmap: [UInt8] = .init(repeating: 0, count: 4)

        let context: CIContext = .init(
            options: [
                .workingColorSpace: kCFNull as Any
            ]
        )
        context.render(
            outputImage,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(
                origin: CGPoint.zero,
                size: CGSize(dimension: 1)
            ),
            format: .RGBA8,
            colorSpace: nil
        )

        let red: CGFloat = .init(bitmap[0]) / 255 // Unsafe
        let green: CGFloat = .init(bitmap[1]) / 255 // Unsafe
        let blue: CGFloat = .init(bitmap[2]) / 255 // Unsafe
        let alpha: CGFloat = .init(bitmap[3]) / 255 // Unsafe

        return UIColor(
            red: red,
            green: green,
            blue: blue,
            alpha: alpha
        )
    }
}

#if DEBUG

import SwiftUI

#Preview {
    guard
        let image: UIImage = .init(
            size: CGSize(dimension: 100),
            color: UIColor.red.mix(with: .blue, by: 0.5)
        ),
        let averageColor: UIColor = image.averageColor
    else {
        return EmptyView()
    }

    return Color(uiColor: averageColor)
}

#endif

#endif
