//
//  UserDefaultsServiceError.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 08.09.24.
//

import Foundation

/// Error that occurs during the operations in `UserDefaultsService`.
///
/// Description is read from `VCoreLocalizationProvider`.
@MemberwiseInitializable(accessLevelModifier: .private)
nonisolated public struct UserDefaultsServiceError: BaseErrorProtocol {
    // MARK: Properties
    public static let domain: String = "com.vakhtang-kontridze.vcore.user-defaults-service"
    public let code: Int
    public let description: String

    // MARK: Initializers
    /// Indicates that get operation has failed.
    public static var failedToGet: Self {
        .init(
            code: 1,
            description: VCoreLocalizationManager.shared.localizationProvider.userDefaultsServiceErrorFailedToGetDescription
        )
    }

    /// Indicates that set operation has failed.
    public static var failedToSet: Self {
        .init(
            code: 2,
            description: VCoreLocalizationManager.shared.localizationProvider.userDefaultsServiceErrorFailedToSetDescription
        )
    }

    /// Indicates that delete operation has failed.
    public static var failedToDelete: Self {
        .init(
            code: 3,
            description: VCoreLocalizationManager.shared.localizationProvider.userDefaultsServiceErrorFailedToDeleteDescription
        )
    }
}
