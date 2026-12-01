//
//  CodingKeysGeneration.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 08.01.24.
//

import Foundation

/// Adds `CodingKeys` to a declaration.
///
/// If `accessLevelModifier` is `nil`, it will be inherited from the type.
///
///     @CodingKeysGeneration
///     nonisolated struct PlayerSettings: Codable { // Stored in `UserDefaults`
///         @CKGProperty let volume: Double
///         @CKGProperty("autoPlay") let isAutoplayEnabled: Bool // Legacy key
///         @CKGProperty let playbackRate: Double
///
///         var hasUnsavedChanges: Bool = false
///     }
///
///     // Generates
///     internal nonisolated enum CodingKeys: String, CodingKey {
///         case volume
///         case isAutoplayEnabled = "autoPlay"
///         case playbackRate
///     }
///
@attached(member, names: named(CodingKeys))
public macro CodingKeysGeneration(
    accessLevelModifier: AccessLevelModifierKeyword? = nil
) = #externalMacro(
    module: "VCoreMacrosImplementation",
    type: "CodingKeysGenerationMacro"
)

/// Attaches custom `Codable` key to a property.
///
/// For additional info, refer to `CodingKeysGeneration`.
@attached(peer)
public macro CKGProperty(
    _ key: String? = nil
) = #externalMacro(
    module: "VCoreMacrosImplementation",
    type: "CKGPropertyMacro"
)
