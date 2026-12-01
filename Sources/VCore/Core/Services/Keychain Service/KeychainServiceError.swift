//
//  KeychainServiceError.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 23.07.22.
//

import Foundation

/// Error that occurs during the operations in `KeychainService`.
///
/// Description is read from `VCoreLocalizationProvider`.
@MemberwiseInitializable(accessLevelModifier: .private)
nonisolated public struct KeychainServiceError: BaseErrorProtocol {
    // MARK: Properties
    public static let domain: String = "com.vakhtang-kontridze.vcore.keychain-service"
    public let code: Int
    public let description: String

    // MARK: Initializers
    /// Indicates that get operation has failed.
    public static var failedToGet: Self {
        .init(
            code: 1,
            description: VCoreLocalizationManager.shared.localizationProvider.keychainServiceErrorFailedToGetDescription
        )
    }

    /// Indicates that set operation has failed.
    public static var failedToSet: Self {
        .init(
            code: 2,
            description: VCoreLocalizationManager.shared.localizationProvider.keychainServiceErrorFailedToSetDescription
        )
    }

    /// Indicates that delete operation has failed.
    public static var failedToDelete: Self {
        .init(
            code: 3,
            description: VCoreLocalizationManager.shared.localizationProvider.keychainServiceErrorFailedToDeleteDescription
        )
    }
}
