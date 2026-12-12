//
//  StringRemovingCharacterSetTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 09.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct StringRemovingCharacterSetTests {
    // MARK: Tests
    @Test
    func returnsStringWithCharacterSetRemoved() {
        #expect("+0123456789".removing(.symbols) == "0123456789")
    }

    @Test
    func removesCharacterSet() {
        var string: String = "+0123456789"
        string.remove(.symbols)

        #expect(string == "0123456789")
    }

    @Test
    func returnsStringWithCharacterSetsRemoved() {
        #expect("+0123456789A".removing([.symbols, .letters]) == "0123456789")
    }

    @Test
    func removesCharacterSets() {
        var string: String = "+0123456789A"
        string.remove([.symbols, .letters])

        #expect(string == "0123456789")
    }
}
