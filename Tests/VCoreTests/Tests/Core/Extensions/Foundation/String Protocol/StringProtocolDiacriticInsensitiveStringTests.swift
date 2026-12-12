//
//  StringProtocolDiacriticInsensitiveStringTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 13.07.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct StringProtocolDiacriticInsensitiveStringTests {
    // MARK: Tests
    @Test
    func removesDiacritics() {
        #expect("À".diacriticInsensitiveString() == "A")
    }
}
