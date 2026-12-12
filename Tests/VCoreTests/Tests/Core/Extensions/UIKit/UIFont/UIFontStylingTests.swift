//
//  UIFontStylingTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit)

import Testing
import UIKit
@testable import VCore

nonisolated struct UIFontStylingTests {
    // MARK: Tests
    @Test
    func addsItalicTrait() throws {
        let font: UIFont = .systemFont(ofSize: 17)

        let italicFont: UIFont = try #require(font.withItalicStyling())

        #expect(italicFont.fontDescriptor.symbolicTraits.contains(.traitItalic))
    }

    @Test
    func addsBoldTrait() throws {
        let font: UIFont = .systemFont(ofSize: 17)

        let boldFont: UIFont = try #require(font.withBoldStyling())

        #expect(boldFont.fontDescriptor.symbolicTraits.contains(.traitBold))
    }
}

#endif
