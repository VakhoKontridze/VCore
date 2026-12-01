//
//  VCoreLocalizationManager.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 17.05.22.
//

import Foundation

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
        get { queue.sync { _localizationProvider } }
        set { queue.sync(flags: .barrier) { _localizationProvider = newValue } }
    }
    private var _localizationProvider: any VCoreLocalizationProvider = DefaultVCoreLocalizationProvider()

    // MARK: Properties - Queue
    private let queue: DispatchQueue = .init(
        label: "com.vakhtang-kontridze.vcore.vcore-localization-manager",
        attributes: .concurrent
    )

    // MARK: Initializers
    private init() {}
}

/// Localization provider in package.
///
/// Alternately, consider using `VCoreHumanReadableLocalizationProvider`
/// that automatically localized errors from `DefaultLocalizationProvider`, and only exposes human-readable `String`s.
nonisolated public protocol VCoreLocalizationProvider {
    /// Localized value for error title in alerts.
    var alertErrorTitle: String { get }

    /// Localized value for `ok` button in alerts.
    var alertOKButtonTitle: String { get }

    /// Localized value for `done` button in `ResponderChainUIToolbar` and `View.responderChainToolbar(...)`.
    var responderChainToolbarDoneButtonTitle: String { get }

    /// Localized value for description of `UnknownCaseEncodingError.unknownCase`.
    ///
    /// Default implementation returns an English value.
    var unknownCaseEncodingErrorDescription: String { get }
}

nonisolated extension VCoreLocalizationProvider {
    public var unknownCaseEncodingErrorDescription: String { "This holds a value this version of the app doesn't support. Update the app to save it." }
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

    /// Localized value for description of `UnknownCaseEncodingError.unknownCase`.
    public var unknownCaseEncodingErrorDescription: String { "This holds a value this version of the app doesn't support. Update the app to save it." }
}
