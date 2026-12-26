//
//  LocaleIsEquivalentTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 03.02.23.
//

import Foundation
import Testing
import VCore

nonisolated struct LocaleIsEquivalentTests {
    // MARK: Tests - Language Code
    @Test
    func isNotEquivalentWhenLanguageCodesDiffer() {
        let lhs: Locale = .init(identifier: "en")
        let rhs: Locale = .init(identifier: "es")

        #expect(!lhs.isEquivalent(to: rhs))
    }

    // MARK: Tests - Region
    @Test
    func isNotEquivalentWhenRegionsDiffer() {
        let lhs: Locale = .init(identifier: "en_GB")
        let rhs: Locale = .init(identifier: "en_CA")

        #expect(!lhs.isEquivalent(to: rhs))
    }

    @Test(
        arguments: [
            (fallback: "en_US", equivalent: "en_US", nonEquivalent: "en_GB"),
            (fallback: "en_GB", equivalent: "en_GB", nonEquivalent: "en_US")
        ]
    )
    func readsMissingRegionFromFallback(
        fallback: String,
        equivalent: String,
        nonEquivalent: String
    ) {
        let fallback: Locale = .init(identifier: fallback)
        let lhs: Locale = .init(identifier: "en")

        #expect(lhs.isEquivalent(to: Locale(identifier: equivalent), fallback: fallback))
        #expect(!lhs.isEquivalent(to: Locale(identifier: nonEquivalent), fallback: fallback))
    }

    // MARK: Tests - Language Script
    @Test
    func isNotEquivalentWhenLanguageScriptsDiffer() {
        let lhs: Locale = .init(identifier: "zh_Hans")
        let rhs: Locale = .init(identifier: "zh_Hant")

        #expect(!lhs.isEquivalent(to: rhs))
    }

    @Test(
        arguments: [
            (fallback: "en_US", equivalent: "tlh_Latn", nonEquivalent: "tlh_Cyrl"),
            (fallback: "ru_RU", equivalent: "tlh_Cyrl", nonEquivalent: "tlh_Latn")
        ]
    )
    func readsMissingLanguageScriptFromFallback(
        fallback: String,
        equivalent: String,
        nonEquivalent: String
    ) {
        let fallback: Locale = .init(identifier: fallback)
        let lhs: Locale = .init(identifier: "tlh") // Klingon has no usual script for `Locale` to fill in

        #expect(lhs.isEquivalent(to: Locale(identifier: equivalent), fallback: fallback))
        #expect(!lhs.isEquivalent(to: Locale(identifier: nonEquivalent), fallback: fallback))
    }

    // MARK: Tests - All Parts
    @Test
    func isEquivalentWhenLanguageRegionAndScriptMatch() {
        let lhs: Locale = .init(identifier: "zh_Hans_CN")
        let rhs: Locale = .init(identifier: "zh-Hans-CN")

        #expect(lhs.isEquivalent(to: rhs))
    }
}
