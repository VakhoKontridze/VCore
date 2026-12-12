//
//  BoolToggledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 03.09.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct BoolToggledTests {
    // MARK: Tests
    @Test
    func invertsValue() {
        #expect(false.toggled() == true)
        #expect(true.toggled() == false)
    }
}
