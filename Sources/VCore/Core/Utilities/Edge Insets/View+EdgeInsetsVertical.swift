//
//  View+EdgeInsetsVertical.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/1/21.
//

public import SwiftUI

nonisolated extension View {
    /// Adds a specific padding amount to each edge of `View` from `EdgeInsetsVertical`.
    ///
    ///     let insets: EdgeInsetsVertical = .init(
    ///         top: 10,
    ///         bottom: 10
    ///     )
    ///
    ///     var body: some View {
    ///         Text("Lorem Ipsum")
    ///             .padding(insets)
    ///     }
    ///
    public func padding(
        _ insets: EdgeInsetsVertical
    ) -> some View {
        self
            .padding(.top, insets.top)
            .padding(.bottom, insets.bottom)
    }
}
