//
//  Locale+IsEquivalent.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.02.23.
//

public import Foundation

nonisolated extension Locale {
    // MARK: Comparing
    /// Returns `Bool` indicated if two `Locale`s are equivalent.
    ///
    /// During comparison, `region?.identifier` and `language.script?.identifier`
    /// are also considered equal, even if it's present in one `Locale` and absent in another,
    /// as long as it's a code for `current`, which defaults to `Locale.current`.
    ///
    /// For instance, "en" and "en-US" are equivalent, if `Locale.current.region?.identifier` equals "US".
    ///
    ///     let lhs: Locale = .init(identifier: "en")
    ///     let rhs: Locale = .init(identifier: "en-US")
    ///
    ///     lhs == rhs // false
    ///
    ///     lhs.isEquivalent(to: rhs) // true, if `Locale.current.region?.identifier` is "US"
    ///
    public func isEquivalent(
        to other: Locale,
        current: Locale = .current
    ) -> Bool {
        if language.languageCode?.identifier != other.language.languageCode?.identifier {
            return false
        }

        if regionIdentifier(current: current) != other.regionIdentifier(current: current) {
            return false
        }

        if languageScriptIdentifier(current: current) != other.languageScriptIdentifier(current: current) {
            return false
        }

//        if
//            variantIdentifier(current: current) != other.variantIdentifier(current: current)
//        {
//            return false
//        }

        return true
    }

    // MARK: Helpers
    private func regionIdentifier(current: Locale) -> String? {
        region?.identifier ??
        current.region?.identifier
    }

    private func languageScriptIdentifier(current: Locale) -> String? {
        language.script?.identifier ??
        current.language.script?.identifier
    }
}
