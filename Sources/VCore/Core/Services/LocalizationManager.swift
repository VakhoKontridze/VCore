//
//  LocalizationManager.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 14/9/22.
//

public import Foundation
import os
import OSLog

/// Object that manages localization without interfacing with identifiers and `UserDefaults`.
///
/// You can localize `String`s with a simple `extension`:
///
///     nonisolated extension String {
///         var localized: String {
///             LocalizationManager.shared.localize(self)
///         }
///     }
///
/// You can create a simple localization picker, although it would require relaunch for `Bundle` to be updated:
///
///     @Bindable private var localizationManager: LocalizationManager = .shared
///
///     VStack {
///         ForEach(
///             LocalizationManager.locales.sorted { (lhs, rhs) in
///                 lhs.displayNameNative
///                     .isOptionalLess(
///                         than: rhs.displayNameNative,
///                         order: .nilIsGreater
///                     ) {
///                         $0.compare($1, options: .caseInsensitive) == .orderedAscending
///                     }
///             },
///             id: \.identifier
///         ) { locale in
///             Button(
///                 action: {
///                     localizationManager.currentLocale = locale
///                 },
///                 label: {
///                     Text(locale.displayNameNative?.capitalized ?? locale.identifier)
///                         .fontWeight(localizationManager.currentLocale == locale ? .bold : .regular)
///                 }
///             )
///         }
///     }
///
/// You can also preview localization by overriding `currentLocale`:
///
///     #Preview {
///         LocalizationManager.shared.currentLocale = Locale(identifier: "es")
///
///         ContentView()
///     }
///
@Observable
nonisolated public final class LocalizationManager: @unchecked Sendable {
    // MARK: Properties - Singleton
    /// Shared instance of `LocalizationManager`.
    public static let shared: LocalizationManager = .init()

    // MARK: Properties - Locales
    /// `Locale`s.
    @ObservationIgnored public static let locales: [Locale] = Bundle.main
        .localizations
        .map { Locale(identifier: $0) }

    // MARK: Properties - Default Locale
    private var _defaultLocale: Locale

    /// Default `Locale` that will be retrieved in the absence of current value.
    public var defaultLocale: Locale {
        get {
            lock.withLock { _defaultLocale }
        }
        set {
            _ = Self.validateLocaleIsAdded(newValue)

            lock.withLock { _defaultLocale = newValue }
        }
    }

    // MARK: Properties - Current Locale
    private var _currentLocale: Locale

    /// Current `Locale`.
    public var currentLocale: Locale {
        get {
            lock.withLock { _currentLocale }
        }
        set {
            lock.withLock {
                guard newValue != _currentLocale else { return }
                _ = Self.validateLocaleIsAdded(newValue)

                _currentLocale = newValue
                Self.setCurrentLocaleToUserDefaults(newValue)
            }
        }
    }

    // MARK: Properties - Lock
    private let lock: OSAllocatedUnfairLock<Void> = .init()

    // MARK: Initializers
    private init() {
        let _defaultLocale: Locale = {
            guard
                let identifier: String = Bundle.main.preferredLocalizations.first
            else {
                Logger.default.critical("Failed to read the default localization from 'Bundle.main' in 'LocalizationManager'")
                fatalError()
            }

            return Locale(identifier: identifier)
        }()
        self._defaultLocale = _defaultLocale

        self._currentLocale = {
            if
                let currentLocaleUserDefaults: Locale = Self.getCurrentLocaleFromUserDefaults(),
                Self.validateLocaleIsAdded(currentLocaleUserDefaults)
            {
                return currentLocaleUserDefaults

            } else {
                let currentLocale: Locale = _defaultLocale
                Self.setCurrentLocaleToUserDefaults(currentLocale)
                return currentLocale
            }
        }()
    }

    // MARK: Operations
    /// Returns localized `String` from the given table and `Bundle`.
    public func localize(
        _ key: String,
        table: String? = nil,
        bundle: Bundle? = nil,
        comment: StaticString? = nil
    ) -> String {
        .init(
            localized: String.LocalizationValue(key),
            table: table,
            bundle: bundle,
            locale: currentLocale,
            comment: comment
        )
    }

    // MARK: Helpers
    private static func getCurrentLocaleFromUserDefaults() -> Locale? {
        guard
            let identifier: String = (UserDefaults.standard.object(forKey: "AppleLanguages") as? [String])?.first,
            let locale: Locale = Self.locales.first(where: { $0.isEquivalent(to: Locale(identifier: identifier)) }) // Region code may be attached
        else {
            return nil
        }

        UserDefaults.standard.set([locale.identifier], forKey: "AppleLanguages") // Strips region code

        return locale
    }

    private static func setCurrentLocaleToUserDefaults(
        _ locale: Locale
    ) {
        UserDefaults.standard.set([locale.identifier], forKey: "AppleLanguages")
    }

    private static func validateLocaleIsAdded(
        _ locale: Locale
    ) -> Bool {
        if Self.locales.contains(locale) {
            return true
        } else {
            Logger.default.warning("Localization '\(locale.identifier)' is not added to 'Bundle.main'")
            return false
        }
    }
}
