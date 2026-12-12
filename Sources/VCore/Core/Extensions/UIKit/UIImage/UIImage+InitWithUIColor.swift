//
//  UIImage+InitWithUIColor.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit)

public import UIKit

nonisolated extension UIImage {
    /// Initializes `UIImage` with `CGSize` and `UIColor`.
    ///
    ///     let image: UIImage = .init(
    ///         size: CGSize(dimension: 100),
    ///         color: .systemBlue
    ///     )!
    ///
    public convenience init?(size: CGSize, color: UIColor) {
#if os(watchOS)

        UIGraphicsBeginImageContextWithOptions(size, false, 1)
        defer { UIGraphicsEndImageContext() }

        color.setFill()

        UIRectFill(
            CGRect(
                origin: .zero,
                size: size
            )
        )

        guard let cgImage: CGImage = UIGraphicsGetImageFromCurrentImageContext()?.cgImage else {
            return nil
        }

        self.init(cgImage: cgImage)

#else

        let format: UIGraphicsImageRendererFormat = .init()
        format.scale = 1 // `CGImage` carries no scale, so display's would multiply the size

        let renderer: UIGraphicsImageRenderer = .init(size: size, format: format)

        let renderedImage: UIImage = renderer.image { _ in
            color.setFill()

            UIRectFill(
                CGRect(
                    origin: .zero,
                    size: size
                )
            )
        }

        guard let cgImage: CGImage = renderedImage.cgImage else {
            return nil
        }

        self.init(cgImage: cgImage)

#endif
    }
}

#endif
