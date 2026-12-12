//
//  LocaleIsEquivalentTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 03.02.23.
//

import Foundation
import Testing
@testable import VCore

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

    @Test
    func missingRegionFallsBackToCurrentRegion() {
        let current: Locale = .init(identifier: "en_US")
        let lhs: Locale = .init(identifier: "en")

        #expect(lhs.isEquivalent(to: Locale(identifier: "en_US"), current: current))
        #expect(!lhs.isEquivalent(to: Locale(identifier: "en_GB"), current: current))
    }

    // MARK: Tests - Language Script
    @Test
    func isNotEquivalentWhenLanguageScriptsDiffer() {
        let lhs: Locale = .init(identifier: "zh_Hans")
        let rhs: Locale = .init(identifier: "zh_Hant")

        #expect(!lhs.isEquivalent(to: rhs))
    }

    @Test
    func missingLanguageScriptFallsBackToCurrentLanguageScript() {
        let current: Locale = .init(identifier: "en_US")
        let lhs: Locale = .init(identifier: "tlh") // Klingon has no usual script for `Locale` to fill in

        #expect(lhs.isEquivalent(to: Locale(identifier: "tlh_Latn"), current: current))
        #expect(!lhs.isEquivalent(to: Locale(identifier: "tlh_Cyrl"), current: current))
    }

    // MARK: Tests - All Parts
    @Test
    func isEquivalentWhenLanguageRegionAndScriptMatch() {
        let lhs: Locale = .init(identifier: "zh_Hans_CN")
        let rhs: Locale = .init(identifier: "zh-Hans-CN")

        #expect(lhs.isEquivalent(to: rhs))
    }
}
