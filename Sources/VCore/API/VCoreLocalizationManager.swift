//
//  VCoreLocalizationManager.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 17.05.22.
//

import Foundation
import os

/// Object that manages localization in the package.
///
/// `localizationProvider` in `shared` instance can be set to override the localized values.
///
///     nonisolated struct VCoreLocalizationProviderImplementation: VCoreLocalizationProvider { ... }
///
///     VCoreLocalizationManager.shared.localizationProvider = VCoreLocalizationProviderImplementation()
///
nonisolated public final class VCoreLocalizationManager: @unchecked Sendable {
    // MARK: Properties - Singleton
    /// Shared instance of `VCoreLocalizationManager`.
    public static let shared: VCoreLocalizationManager = .init()

    // MARK: Properties - Localization
    /// Localization provider.
    public var localizationProvider: any VCoreLocalizationProvider {
        get { lock.withLockUnchecked { $0.localizationProvider } }
        set { lock.withLockUnchecked { $0.localizationProvider = newValue } }
    }

    // MARK: Properties - Lock
    private let lock: OSAllocatedUnfairLock<State> = .init(uncheckedState: State()) // Unchecked, as `VCoreLocalizationProvider` isn't `Sendable`

    // MARK: Initializers
    private init() {}

    // MARK: Types
    nonisolated private struct State {
        var localizationProvider: any VCoreLocalizationProvider = DefaultVCoreLocalizationProvider()
    }
}

/// Localization provider in package.
///
/// No property has a default implementation, so that a conforming type doesn't compile until it localizes every value.
nonisolated public protocol VCoreLocalizationProvider {
    /// Localized value for error title in alerts.
    var alertErrorTitle: String { get }

    /// Localized value for `ok` button in alerts.
    var alertOKButtonTitle: String { get }

    /// Localized value for `done` button in `ResponderChainUIToolbar` and `View.responderChainToolbar(...)`.
    var responderChainToolbarDoneButtonTitle: String { get }

    /// Localized value for description of `CastingError`.
    var castingErrorDescription: String { get }

    /// Localized value for description of `ImageRepositoryError.imageNotInCache`.
    var imageRepositoryErrorImageNotInCacheDescription: String { get }

    /// Localized value for description of `ImageRepositoryError.failedToCreateImage`.
    var imageRepositoryErrorFailedToCreateImageDescription: String { get }

    /// Localized value for description of `ImageRepositoryError.failedToResizeImage`.
    var imageRepositoryErrorFailedToResizeImageDescription: String { get }

    /// Localized value for description of `KeychainServiceError.failedToGet`.
    var keychainServiceErrorFailedToGetDescription: String { get }

    /// Localized value for description of `KeychainServiceError.failedToSet`.
    var keychainServiceErrorFailedToSetDescription: String { get }

    /// Localized value for description of `KeychainServiceError.failedToDelete`.
    var keychainServiceErrorFailedToDeleteDescription: String { get }

    /// Localized value for description of `UnknownCaseEncodingError.unknownCase`.
    var unknownCaseEncodingErrorDescription: String { get }

    /// Localized value for description of `UserDefaultsServiceError.failedToGet`.
    var userDefaultsServiceErrorFailedToGetDescription: String { get }

    /// Localized value for description of `UserDefaultsServiceError.failedToSet`.
    var userDefaultsServiceErrorFailedToSetDescription: String { get }

    /// Localized value for description of `UserDefaultsServiceError.failedToDelete`.
    var userDefaultsServiceErrorFailedToDeleteDescription: String { get }

    /// Localized value for description of `WithTimeoutError.timeout`.
    var withTimeoutErrorTimeoutDescription: String { get }

    /// Localized value for description of `WithTimeoutError.failedToGetResult`.
    var withTimeoutErrorFailedToGetResultDescription: String { get }
}

/// Defaults VCore localization provider.
nonisolated public struct DefaultVCoreLocalizationProvider: VCoreLocalizationProvider, Sendable {
    // MARK: Initializers
    /// Initializes `DefaultVCoreLocalizationProvider`.
    public init() {}

    // MARK: VCore Localization Provider
    /// Localized value for error title in alerts.
    public var alertErrorTitle: String { "Something Went Wrong" }

    /// Localized value for `ok` button in alerts.
    public var alertOKButtonTitle: String { "OK" }

    /// Localized value for `done` button in `ResponderChainUIToolbar` and `View.responderChainToolbar(...)`.
    public var responderChainToolbarDoneButtonTitle: String { "Done" }

    /// Localized value for description of `CastingError`.
    public var castingErrorDescription: String { "Couldn't read the data" }

    /// Localized value for description of `ImageRepositoryError.imageNotInCache`.
    public var imageRepositoryErrorImageNotInCacheDescription: String { "Couldn't find the image" }

    /// Localized value for description of `ImageRepositoryError.failedToCreateImage`.
    public var imageRepositoryErrorFailedToCreateImageDescription: String { "Couldn't load the image" }

    /// Localized value for description of `ImageRepositoryError.failedToResizeImage`.
    public var imageRepositoryErrorFailedToResizeImageDescription: String { "Couldn't resize the image" }

    /// Localized value for description of `KeychainServiceError.failedToGet`.
    public var keychainServiceErrorFailedToGetDescription: String { "Couldn't read the securely saved data" }

    /// Localized value for description of `KeychainServiceError.failedToSet`.
    public var keychainServiceErrorFailedToSetDescription: String { "Couldn't securely save the data" }

    /// Localized value for description of `KeychainServiceError.failedToDelete`.
    public var keychainServiceErrorFailedToDeleteDescription: String { "Couldn't delete the securely saved data" }

    /// Localized value for description of `UnknownCaseEncodingError.unknownCase`.
    public var unknownCaseEncodingErrorDescription: String { "This holds a value this version of the app doesn't support. Update the app to save it." }

    /// Localized value for description of `UserDefaultsServiceError.failedToGet`.
    public var userDefaultsServiceErrorFailedToGetDescription: String { "Couldn't read the saved data" }

    /// Localized value for description of `UserDefaultsServiceError.failedToSet`.
    public var userDefaultsServiceErrorFailedToSetDescription: String { "Couldn't save the data" }

    /// Localized value for description of `UserDefaultsServiceError.failedToDelete`.
    public var userDefaultsServiceErrorFailedToDeleteDescription: String { "Couldn't delete the saved data" }

    /// Localized value for description of `WithTimeoutError.timeout`.
    public var withTimeoutErrorTimeoutDescription: String { "This took too long" }

    /// Localized value for description of `WithTimeoutError.failedToGetResult`.
    public var withTimeoutErrorFailedToGetResultDescription: String { "Couldn't get a result" }
}
