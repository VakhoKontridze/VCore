//
//  PaginatedDataStateLoader+AutoLoad.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 1/12/26.
//

public import SwiftUI

extension View {
    /// Loads the first page of `PaginatedDataStateLoader` whenever its `contentGate` is `idle` while `View` is shown,
    /// such as on appear, or after `PaginatedDataStateLoader.reset(request:)`.
    ///
    /// Load is skipped while `isEnabled` is `false`, and performed once it becomes `true`.
    ///
    ///     var body: some View {
    ///         listView
    ///             .autoLoad(
    ///                 loader: listLoader,
    ///                 onError: { onError($0) }
    ///             )
    ///             .onChange(of: filter) { listLoader.reset(request: filter) }
    ///     }
    ///
    public func autoLoad<Element, Request, Cursor>(
        loader: PaginatedDataStateLoader<Element, Request, Cursor>,
        isEnabled: Bool = true,
        onError: (@MainActor (any Error) -> Void)? = nil
    ) -> some View {
        self
            .autoLoad(
                loader.state.contentGate,
                isEnabled: isEnabled,
                perform: {
                    loader.load(.onLoad, onError: onError)
                }
            )
            .onChange(of: loader.resetCount) {
                if
                    isEnabled,
                    loader.state.contentGate.is(.idle)
                {
                    loader.load(.onLoad, onError: onError) // Dropped if the state's own change has started it
                }
            }
    }
}
