//
//  View+EdgeInsetsHorizontal.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/1/21.
//

public import SwiftUI

nonisolated extension View {
    /// Adds a specific padding amount to each edge of `View` from `EdgeInsetsHorizontal`.
    ///
    ///     let insets: EdgeInsetsHorizontal = .init(
    ///         leading: 10,
    ///         trailing: 10
    ///     )
    ///
    ///     var body: some View {
    ///         Text("Lorem Ipsum")
    ///             .padding(insets)
    ///     }
    ///
    public func padding(
        _ insets: EdgeInsetsHorizontal
    ) -> some View {
        self
            .padding(.leading, insets.leading)
            .padding(.trailing, insets.trailing)
    }
}
