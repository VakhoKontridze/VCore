//
//  GenericStateAndModel_OffOn.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.07.22.
//

public import SwiftUI
#if canImport(UIKit)
public import UIKit
#elseif canImport(AppKit)
public import AppKit
#endif

/// Enumeration that represents state.
nonisolated public enum GenericState_OffOn: Int, Sendable, CaseIterable {
    // MARK: Cases
    /// Off.
    case off

    /// On.
    case on

    // MARK: Initializers
    /// Initializes `GenericState_OffOn` with flags.
    public init(
        isOn: Bool
    ) {
        switch isOn {
        case false: self = .off
        case true: self = .on
        }
    }

    // MARK: Next State
    /// Goes to the next state.
    public mutating func setNextState() {
        switch self {
        case .off: self = .on
        case .on: self = .off
        }
    }
}

nonisolated extension Binding<GenericState_OffOn> {
    /// Initializes `GenericState_OffOn` with `Bool`.
    public init(
        isOn: Binding<Bool>
    ) {
        self.init(
            get: { GenericState_OffOn(isOn: isOn.wrappedValue) },
            set: { isOn.wrappedValue = $0 == .on }
        )
    }
}

/// Model containing generic state-bound values.
@MemberwiseInitializable(
    comment: "/// Initializes `GenericStateModel_OffOn` with values."
)
nonisolated public struct GenericStateModel_OffOn<Value> {
    // MARK: Properties
    /// Off value.
    public var off: Value

    /// On value.
    public var on: Value

    // MARK: Initializers
    /// Initializes `GenericStateModel_OffOn` with value.
    public init(
        _ value: Value
    ) {
        self.off = value
        self.on = value
    }

    // MARK: Initializers - Dimensions
    /// Initializes `GenericStateModel_OffOn` with `0` `CGFloat` values.
    public static var zero: GenericStateModel_OffOn<CGFloat> {
        .init(0)
    }

    // MARK: Initializers - Colors
    /// Initializes `GenericStateModel_OffOn` with `clear` `Color` values.
    public static var clearColors: GenericStateModel_OffOn<Color> {
        .init(.clear)
    }

#if canImport(UIKit)

    /// Initializes `GenericStateModel_OffOn` with `clear` `UIColor` values.
    public static var clearUIColors: GenericStateModel_OffOn<UIColor> {
        .init(.clear)
    }

#elseif canImport(AppKit)

    /// Initializes `GenericStateModel_OffOn` with `clear` `NSColor` values.
    public static var clearNSColors: GenericStateModel_OffOn<NSColor> {
        .init(.clear)
    }

#endif

    // MARK: Initializers - Model Casting
    /// Initializes `GenericStateModel_OffOn` with `GenericStateModel_OffOnDisabled`.
    public init(
        _ model: GenericStateModel_OffOnDisabled<Value>
    ) {
        self.init(
            off: model.off,
            on: model.on
        )
    }

    /// Initializes `GenericStateModel_OffOn` with `GenericStateModel_OffOnPressed`.
    public init(
        _ model: GenericStateModel_OffOnPressed<Value>
    ) {
        self.init(
            off: model.off,
            on: model.on
        )
    }

    /// Initializes `GenericStateModel_OffOn` with `GenericStateModel_OffOnPressedDisabled`.
    public init(
        _ model: GenericStateModel_OffOnPressedDisabled<Value>
    ) {
        self.init(
            off: model.off,
            on: model.on
        )
    }

    // MARK: Map
    /// Returns `GenericStateModel_OffOn`  containing the results of mapping the given closure over the values.
    public func map<NewValue>(
        _ transform: (Value) throws -> NewValue
    ) rethrows -> GenericStateModel_OffOn<NewValue> {
        .init(
            off: try transform(off),
            on: try transform(on)
        )
    }
}

nonisolated extension GenericStateModel_OffOn: Equatable where Value: Equatable {}

nonisolated extension GenericStateModel_OffOn: Hashable where Value: Hashable {}

nonisolated extension GenericStateModel_OffOn: Sendable where Value: Sendable {}

nonisolated extension GenericStateModel_OffOn {
    /// Maps state to model.
    public func value(
        for state: GenericState_OffOn
    ) -> Value {
        switch state {
        case .off: off
        case .on: on
        }
    }
}
