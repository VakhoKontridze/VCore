//
//  UnknownCaseEncodingError.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

import Foundation

/// Error that occurs when `unknown` case of `UnknownCaseCodable` is encoded.
///
/// Description is read from `VCoreLocalizationProvider.unknownCaseEncodingErrorDescription`.
@MemberwiseInitializable(accessLevelModifier: .private)
nonisolated public struct UnknownCaseEncodingError: BaseErrorProtocol {
    // MARK: Properties
    public static let domain: String = "com.vakhtang-kontridze.vcore.unknown-case-encoding"
    public let code: Int
    public let description: String

    // MARK: Initializers
    /// Indicates that a value this build doesn't know was encoded.
    public static var unknownCase: Self {
        .init(
            code: 1,
            description: VCoreLocalizationManager.shared.localizationProvider.unknownCaseEncodingErrorDescription
        )
    }
}
