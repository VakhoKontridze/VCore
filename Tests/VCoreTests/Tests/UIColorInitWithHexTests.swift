//
//  UIColorInitWithHexTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 20.05.23.
//

#if canImport(UIKit)

import Testing
import UIKit
@testable import VCore

nonisolated struct UIColorInitWithHexTests {
    // MARK: Tests - String
    @Test
    func initializesWithHexString() {
        #expect(
            UIColor(hex: "#007AFF") ==
            UIColor(
                red: 0/255,
                green: 122/255,
                blue: 255/255,
                alpha: 1
            )
        )

        #expect(
            UIColor(hex: "007AFF") ==
            UIColor(
                red: 0/255,
                green: 122/255,
                blue: 255/255,
                alpha: 1
            )
        )
    }

    @Test
    func returnsNilForInvalidHexString() {
        #expect(UIColor(hex: "#000000007AFF") == nil)
        #expect(UIColor(hex: "GGGGGG") == nil)
    }

    // MARK: Tests - UInt
    @Test
    func initializesWithHexUInt() {
        #expect(
            UIColor(hex: 0x007AFF) ==
            UIColor(
                red: 0/255,
                green: 122/255,
                blue: 255/255,
                alpha: 1
            )
        )

        #expect(
            UIColor(hex: 0x000000007AFF) == // +0(6)
            UIColor(
                red: 0/255,
                green: 122/255,
                blue: 255/255,
                alpha: 1
            )
        )
    }
}

#endif
