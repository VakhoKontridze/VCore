//
//  UIFont+Styling.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/5/21.
//

#if canImport(UIKit)

public import UIKit

nonisolated extension UIFont {
    /// Returns `UIFont` with italic styling.
    ///
    ///     let systemFont: UIFont = .systemFont(ofSize: 13)
    ///     let italicSystemFont: UIFont? = systemFont.withItalicStyling()
    ///
    public func withItalicStyling() -> UIFont? {
        fontDescriptor.withSymbolicTraits(.traitItalic).map { UIFont(descriptor: $0, size: 0) }
    }

    /// Returns `UIFont` with bold styling.
    ///
    ///     let systemFont: UIFont = .systemFont(ofSize: 13)
    ///     let boldSystemFont: UIFont? = systemFont.withBoldStyling()
    ///
    public func withBoldStyling() -> UIFont? {
        fontDescriptor.withSymbolicTraits(.traitBold).map { UIFont(descriptor: $0, size: 0) }
    }
}

#if DEBUG

import SwiftUI

#Preview {
    let font: UIFont = .systemFont(ofSize: 17)

    VStack {
        Text("Lorem ipsum")
            .font(Font(font))

        if
            let font: UIFont = font.withItalicStyling()
        {
            Text("Lorem ipsum")
                .font(Font(font))
        }

        if
            let font: UIFont = font.withBoldStyling()
        {
            Text("Lorem ipsum")
                .font(Font(font))
        }
    }
    .padding()
}

#endif

#endif
