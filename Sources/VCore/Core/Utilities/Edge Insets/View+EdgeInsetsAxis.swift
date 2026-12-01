//
//  View+EdgeInsetsAxis.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/1/21.
//

public import SwiftUI

nonisolated extension View {
    /// Adds a specific padding amount to each edge of `View` from `EdgeInsetsAxis`.
    ///
    ///     let insets: EdgeInsetsAxis = .init(
    ///         horizontal: 10,
    ///         vertical: 10
    ///     )
    ///
    ///     var body: some View {
    ///         Text("Lorem Ipsum")
    ///             .padding(insets)
    ///     }
    ///
    public func padding(
        _ insets: EdgeInsetsAxis
    ) -> some View {
        self
            .padding(.leading, insets.horizontal)
            .padding(.trailing, insets.horizontal)
            .padding(.top, insets.vertical)
            .padding(.bottom, insets.vertical)
    }
}
