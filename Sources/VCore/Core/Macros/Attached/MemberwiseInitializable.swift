//
//  MemberwiseInitializable.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 22.05.24.
//

import Foundation

/// Generates memberwise initializer.
///
/// If `accessLevelModifier` is `nil`, it will be inherited from the type.
///
/// You can use `"*": .omit` wildcard in `parameterDefaultValues` to remove all default values from parameters.
/// This is particularly useful when dealing with `Optional` properties, that by default, have `nil` values in initializer.
///
/// By default, only `var` `Optional` properties get a `nil` default value in the initializer.
/// You can use `.nil` in `parameterDefaultValues` to give it to a `let` `Optional` property, without a `nil` coercion warning of `.value(nil)`.
/// It can't be used on a property that isn't `Optional`, or as a wildcard.
///
///     @MemberwiseInitializable(
///         parameterDefaultValues: ["subtitle": .nil]
///     )
///     nonisolated struct Item {
///         let subtitle: String?
///     }
///
///     // Generates
///     internal init(
///         subtitle: String? = nil
///     ) {
///         self.subtitle = subtitle
///     }
///
///     @MemberwiseInitializable(
///         externalParameterNames: ["url": "_"]
///     )
///     nonisolated public struct FetchImageParameters: Sendable {
///         public let url: String
///         public let completion: @Sendable (String) async throws -> UIImage
///     }
///
///     // Generates
///     public init(
///         _ url: String,
///         completion: @Sendable (String) async throws -> UIImage
///     ) {
///         self.url = url
///         self.completion = completion
///     }
///
@attached(member, names: named(init))
public macro MemberwiseInitializable(
    accessLevelModifier: AccessLevelModifierKeyword? = nil,
    externalParameterNames: [String: String] = [:],
    parameterDefaultValues: [String: MemberwiseInitializableParameterDefaultValue] = [:],
    excludedParameters: [String] = [],
    comment: String? = nil
) = #externalMacro(module: "VCoreMacrosImplementation", type: "MemberwiseInitializableMacro")

/// Default parameter value in `MemberwiseInitializable`.
nonisolated public enum MemberwiseInitializableParameterDefaultValue {
    /// Value.
    case value(Any)

    /// `nil` value.
    ///
    /// Can only be used on `Optional` properties.
    case `nil`

    /// Omitted value.
    case omit
}
