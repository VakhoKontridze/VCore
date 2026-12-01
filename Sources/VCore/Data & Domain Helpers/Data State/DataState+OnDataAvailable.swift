//
//  DataState+OnDataAvailable.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 14/8/26.
//

public import SwiftUI

extension View {
    /// Performs an action with fetched value when `DataState` becomes `success` while `View` is shown, or is already `success` on appear.
    ///
    /// If `performsOnlyOnce` is `true`, action is performed only for the first value.
    /// Action is skipped while `isEnabled` is `false`, and performed once it becomes `true`.
    ///
    ///     var body: some View {
    ///         contentView
    ///             .autoLoad(settingStore.remoteSettingsState, perform: fetchRemoteSettings)
    ///             .onDataAvailable(settingStore.remoteSettingsState, perform: setLocalProperties)
    ///     }
    ///
    public func onDataAvailable<Success, Failure>(
        _ state: DataState<Success, Failure>,
        isEnabled: Bool = true,
        performsOnlyOnce: Bool = true,
        perform: @escaping (Success) -> Void
    ) -> some View {
        modifier(
            OnDataAvailableViewModifier(
                state: state,
                isEnabled: isEnabled,
                performsOnlyOnce: performsOnlyOnce,
                perform: perform
            )
        )
    }
}

private struct OnDataAvailableViewModifier<Success, Failure>: ViewModifier {
    // MARK: Properties
    private let state: DataState<Success, Failure>
    private let isEnabled: Bool
    private let performsOnlyOnce: Bool
    private let perform: (Success) -> Void

    @State private var hasPerformed: Bool = false

    // MARK: Initializers
    init(
        state: DataState<Success, Failure>,
        isEnabled: Bool,
        performsOnlyOnce: Bool,
        perform: @escaping (Success) -> Void
    ) {
        self.state = state
        self.isEnabled = isEnabled
        self.performsOnlyOnce = performsOnlyOnce
        self.perform = perform
    }

    // MARK: Body
    func body(content: Content) -> some View {
        content
            .onAppear {
                if
                    isEnabled,
                    !(performsOnlyOnce && hasPerformed),
                    case .success(let value) = state
                {
                    hasPerformed = true
                    perform(value)
                }
            }
            .onChange(of: DataStateChange(state)) { (_, newValue) in
                if
                    isEnabled,
                    !(performsOnlyOnce && hasPerformed),
                    case .success(let value) = newValue.state
                {
                    hasPerformed = true
                    perform(value)
                }
            }
            .onChange(of: isEnabled) { (_, newValue) in
                if
                    newValue,
                    !(performsOnlyOnce && hasPerformed),
                    case .success(let value) = state
                {
                    hasPerformed = true
                    perform(value)
                }
            }
    }
}

// Needed, as `DataState` isn't always `Equatable`
private struct DataStateChange<Success, Failure>: Equatable {
    // MARK: Properties
    let state: DataState<Success, Failure>
    let name: DataState<Success, Failure>.Name

    // MARK: Initializers
    init(
        _ state: DataState<Success, Failure>
    ) {
        self.state = state
        self.name = state.toName()
    }

    // MARK: Equatable
    static func == (lhs: Self, rhs: Self) -> Bool {
        isEqual(
            lhs,
            to: rhs,
            by: \.name
        )
    }
}
