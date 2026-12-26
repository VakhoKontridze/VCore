//
//  ColorInitWithHexTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 20.05.23.
//

import SwiftUI
import Testing
@testable import VCore

nonisolated struct ColorInitWithHexTests {
    // MARK: Tests - String
    @Test
    func initializesWithHexString() {
        #expect(
            Color(hex: "#007AFF") ==
            Color(
                red: 0/255,
                green: 122/255,
                blue: 255/255
            )
        )
    }

    @Test
    func returnsNilForInvalidHexString() {
        #expect(Color(hex: "#000000007AFF") == nil)
        #expect(Color(hex: "GGGGGG") == nil)
    }

    // MARK: Tests - UInt
    @Test
    func initializesWithHexUInt() {
        #expect(
            Color(hex: 0x007AFF) ==
            Color(
                red: 0/255,
                green: 122/255,
                blue: 255/255
            )
        )
    }
}
