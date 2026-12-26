//
//  LayoutDirectionOmniTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VCore

nonisolated struct LayoutDirectionOmniTests {
    // MARK: Tests
    @Test(arguments: LayoutDirectionOmni.allCases)
    func returnsToOriginalDirectionWhenReversedTwice(input: LayoutDirectionOmni) {
        #expect(input.reversed().reversed() == input)
    }
}
