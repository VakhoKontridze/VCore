//
//  CGSize+WithReversedDimensions.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

public import CoreGraphics

nonisolated extension CGSize {
    /// Returns `CGSize` with reversed `width` and `height` if condition is met.
    ///
    ///     let size: CGSize = .init(width: 3, height: 4)
    ///         .withReversedDimensions() // 4x3
    ///
    public func withReversedDimensions(
        _ condition: Bool = true
    ) -> Self {
        if condition {
            CGSize(
                width: height,
                height: width
            )

        } else {
            self
        }
    }
}
