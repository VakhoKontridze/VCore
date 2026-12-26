//
//  StringProtocolSubscriptTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 09.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct StringProtocolSubscriptTests {
    // MARK: Tests
    @Test
    func readsCharacterAtIndex() {
        #expect("Lorem Ipsum"[0] == "L")
    }

    @Test
    func writesCharacterAtIndex() {
        var string: String = "Lorem ipsum"
        string[0] = "l"

        #expect(string == "lorem ipsum")
    }
}
