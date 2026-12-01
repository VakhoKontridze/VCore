//
//  View+ShadowWithParameters.swift
//
//  VCore
//  Created by Vakhtang Kontridze on 08.04.23.
//

public import SwiftUI

nonisolated extension View {
    /// Adds a shadow to the `View` with parameters.
    ///
    ///     let parameters: SwiftUIDropShadowParameters = .init(
    ///         color: Color.black.opacity(0.3),
    ///         radius: 10,
    ///         offset: CGPoint(x: 0, y: 10)
    ///     )
    ///
    ///     var body: some View {
    ///         contentView
    ///             .shadow(parameters: parameters)
    ///     }
    ///
    public func shadow(
        parameters: SwiftUIDropShadowParameters
    ) -> some View {
        self
            .shadow(
                color: parameters.color,
                radius: parameters.radius,
                offset: parameters.offset
            )
    }
}

/// Model that can be used to apply shadow to `View`.
@MemberwiseInitializable(
    comment: "/// Initializes `SwiftUIDropShadowParameters` with parameters."
)
public struct SwiftUIDropShadowParameters {
    /// Shadow color.
    public var color: Color

    /// Shadow radius.
    public var radius: CGFloat

    /// Shadow offset.
    public var offset: CGPoint
}
