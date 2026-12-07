//
//  CastingError.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.09.23.
//

import Foundation

/// Error that occurs during casting.
///
/// Description is read from `VCoreLocalizationProvider`, and names no types.
/// Types are kept in `fromType` and `toType`, such as for logging.
@MemberwiseInitializable(accessLevelModifier: .private)
nonisolated public struct CastingError: BaseErrorProtocol {
    // MARK: Properties
    public static let domain: String = "com.vakhtang-kontridze.vcore.casting"
    public let code: Int
    public let description: String

    /// Type that was cast.
    public let fromType: String

    /// Type that the value was cast to.
    public let toType: String

    // MARK: Initializers
    /// Indicates that casting has failed.
    public init(from fromType: String, to toType: String) {
        self.init(
            code: 1,
            description: VCoreLocalizationManager.shared.localizationProvider.castingErrorDescription,
            fromType: fromType,
            toType: toType
        )
    }

    // MARK: Equatable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        isEqual(
            lhs,
            to: rhs,
            by: \.fromType, \.toType
        )
    }
}
