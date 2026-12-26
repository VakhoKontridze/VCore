//
//  StringProtocolContainsOnlyCharacterSetTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 17.06.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct StringProtocolContainsOnlyCharacterSetTests {
    // MARK: Tests
    @Test
    func containsOnlyCharacterSet() {
        #expect("0123456789".contains(only: .decimalDigits))
        #expect(!"+0123456789".contains(only: .decimalDigits))
    }

    @Test
    func containsOnlyCharacterSets() {
        #expect("0123456789A".contains(only: [.decimalDigits, .letters]))
        #expect(!"+0123456789A".contains(only: [.decimalDigits, .letters]))
    }
}
