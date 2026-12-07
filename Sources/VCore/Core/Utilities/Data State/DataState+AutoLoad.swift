//
//  DataState+AutoLoad.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 14/8/26.
//

public import SwiftUI

extension View {
    /// Performs an action whenever `DataState` is `idle` while `View` is shown, such as on appear, or after a reset.
    ///
    /// Action is skipped while `isEnabled` is `false`, and performed once it becomes `true`.
    ///
    ///     var body: some View {
    ///         contentView
    ///             .autoLoad(userStore.currentUserState, perform: fetchCurrentUser)
    ///     }
    ///
    public func autoLoad<Success, Failure>(
        _ state: DataState<Success, Failure>,
        isEnabled: Bool = true,
        perform: @escaping () -> Void
    ) -> some View {
        self
            .onAppear {
                if
                    isEnabled,
                    case .idle = state
                {
                    perform()
                }
            }

            .onChange(of: state.toName()) { (_, newValue) in
                if
                    isEnabled,
                    case .idle = newValue
                {
                    perform()
                }
            }
            .onChange(of: isEnabled) { (_, newValue) in
                if
                    newValue,
                    case .idle = state
                {
                    perform()
                }
            }
    }
}
