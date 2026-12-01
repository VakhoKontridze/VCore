//
//  GenericStateAndModel_DeselectedSelected.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 01.04.23.
//

public import SwiftUI
#if canImport(UIKit)
public import UIKit
#elseif canImport(AppKit)
public import AppKit
#endif

/// Enumeration that represents state.
nonisolated public enum GenericState_DeselectedSelected: Int, Sendable, CaseIterable {
    // MARK: Cases
    /// Deselected.
    case deselected

    /// Selected.
    case selected

    // MARK: Properties
    var isSelected: Bool {
        if case .selected = self { true } else { false }
    }

    // MARK: Initializers
    /// Initializes `GenericState_DeselectedSelected` with flags.
    public init(
        isSelected: Bool
    ) {
        switch isSelected {
        case false: self = .deselected
        case true: self = .selected
        }
    }

    // MARK: Next State
    /// Goes to the next state.
    public mutating func setNextState() {
        switch self {
        case .deselected: self = .selected
        case .selected: self = .deselected
        }
    }
}

nonisolated extension Binding<GenericState_DeselectedSelected> {
    /// Initializes `GenericState_DeselectedSelected` with `Bool`.
    public init(
        isSelected: Binding<Bool>
    ) {
        self.init(
            get: { GenericState_DeselectedSelected(isSelected: isSelected.wrappedValue) },
            set: { isSelected.wrappedValue = $0.isSelected }
        )
    }
}

/// Model containing generic state-bound values.
@MemberwiseInitializable(
    comment: "/// Initializes `GenericStateModel_DeselectedSelected` with values."
)
nonisolated public struct GenericStateModel_DeselectedSelected<Value> {
    // MARK: Properties
    /// Deselected value.
    public var deselected: Value

    /// Selected value.
    public var selected: Value

    // MARK: Initializers
    /// Initializes `GenericStateModel_DeselectedSelected` with value.
    public init(
        _ value: Value
    ) {
        self.deselected = value
        self.selected = value
    }

    // MARK: Initializers - Dimensions
    /// Initializes `GenericStateModel_DeselectedSelected` with `0` `CGFloat` values.
    public static var zero: GenericStateModel_DeselectedSelected<CGFloat> {
        .init(0)
    }

    // MARK: Initializers - Colors
    /// Initializes `GenericStateModel_DeselectedSelected` with `clear` `Color` values.
    public static var clearColors: GenericStateModel_DeselectedSelected<Color> {
        .init(.clear)
    }

#if canImport(UIKit)
    /// Initializes `GenericStateModel_DeselectedSelected` with `clear` `UIColor` values.
    public static var clearUIColors: GenericStateModel_DeselectedSelected<UIColor> {
        .init(.clear)
    }
#elseif canImport(AppKit)
    /// Initializes `GenericStateModel_DeselectedSelected` with `clear` `NSColor` values.
    public static var clearNSColors: GenericStateModel_DeselectedSelected<NSColor> {
        .init(.clear)
    }
#endif

    // MARK: Initializers - Model-Casting
    /// Initializes `GenericStateModel_DeselectedSelected` with `GenericStateModel_DeselectedSelectedDisabled`.
    public init(
        _ model: GenericStateModel_DeselectedSelectedDisabled<Value>
    ) {
        self.init(deselected: model.deselected, selected: model.selected)
    }

    /// Initializes `GenericStateModel_DeselectedSelected` with `GenericStateModel_DeselectedSelectedPressed`.
    public init(
        _ model: GenericStateModel_DeselectedSelectedPressed<Value>
    ) {
        self.init(deselected: model.deselected, selected: model.selected)
    }

    /// Initializes `GenericStateModel_DeselectedSelected` with `GenericStateModel_DeselectedSelectedPressedDisabled`.
    public init(
        _ model: GenericStateModel_DeselectedSelectedPressedDisabled<Value>
    ) {
        self.init(deselected: model.deselected, selected: model.selected)
    }

    // MARK: Map
    /// Returns `GenericStateModel_DeselectedSelected`  containing the results of mapping the given closure over the values.
    public func map<NewValue>(
        _ transform: (Value) throws -> NewValue
    ) rethrows -> GenericStateModel_DeselectedSelected<NewValue> {
        .init(
            deselected: try transform(deselected),
            selected: try transform(selected)
        )
    }
}

nonisolated extension GenericStateModel_DeselectedSelected: Equatable where Value: Equatable {}

nonisolated extension GenericStateModel_DeselectedSelected: Hashable where Value: Hashable {}

nonisolated extension GenericStateModel_DeselectedSelected: Sendable where Value: Sendable {}

nonisolated extension GenericStateModel_DeselectedSelected {
    /// Maps state to model.
    public func value(
        for state: GenericState_DeselectedSelected
    ) -> Value {
        switch state {
        case .deselected: deselected
        case .selected: selected
        }
    }
}
