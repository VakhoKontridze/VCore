//
//  View+InlineNavigationTitle.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/21/21.
//

public import SwiftUI

@available(macOS, unavailable)
@available(tvOS, unavailable)
nonisolated extension View {
    /// Configures the view’s title for purposes of navigation, using a `String` in a inline display mode.
    ///
    ///     var body: some View {
    ///         Text("Lorem Ipsum")
    ///             .inlineNavigationTitle("Home")
    ///     }
    ///
    public func inlineNavigationTitle(
        _ title: String
    ) -> some View {
        self
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }

    /// Configures the view’s title for purposes of navigation, using a `LocalizedStringKey` in a inline display mode.
    ///
    ///     var body: some View {
    ///         Text("Lorem Ipsum")
    ///             .inlineNavigationTitle("Home")
    ///     }
    ///
    public func inlineNavigationTitle(
        _ titleKey: LocalizedStringKey
    ) -> some View {
        self
            .navigationTitle(titleKey)
            .navigationBarTitleDisplayMode(.inline)
    }
}
