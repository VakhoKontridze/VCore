//
//  Locale+IsEquivalent.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.02.23.
//

public import Foundation

nonisolated extension Locale {
    // MARK: Comparing
    /// Returns `Bool` indicating if two `Locale`s are equivalent.
    ///
    /// During comparison, `region?.identifier` and `language.script?.identifier`
    /// are also considered equal, even if it's present in one `Locale` and absent in another,
    /// as long as it's a code for `fallback`, which defaults to `Locale.current`.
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
        fallback: Locale = .current
    ) -> Bool {
        if language.languageCode?.identifier != other.language.languageCode?.identifier {
            return false
        }

        if regionIdentifier(fallback: fallback) != other.regionIdentifier(fallback: fallback) {
            return false
        }

        if
            languageScriptIdentifier(fallback: fallback) != other.languageScriptIdentifier(fallback: fallback)
        {
            return false
        }

//        if
//            variantIdentifier(fallback: fallback) != other.variantIdentifier(fallback: fallback)
//        {
//            return false
//        }

        return true
    }

    // MARK: Helpers
    private func regionIdentifier(fallback: Locale) -> String? {
        region?.identifier ??
        fallback.region?.identifier
    }

    private func languageScriptIdentifier(fallback: Locale) -> String? {
        language.script?.identifier ??
        fallback.language.script?.identifier
    }
}
