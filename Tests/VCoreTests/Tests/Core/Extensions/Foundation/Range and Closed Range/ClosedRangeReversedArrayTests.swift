//
//  ClosedRangeReversedArrayTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.08.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ClosedRangeReversedArrayTests {
    // MARK: Tests
    @Test
    func keepsOrderWhenNotReversed() {
        #expect((1...3).reversedArray(false) == [1, 2, 3])
    }

    @Test
    func reversesOrderWhenReversed() {
        #expect((1...3).reversedArray(true) == [3, 2, 1])
    }

    @Test
    func reversesOrderByDefault() {
        #expect((1...3).reversedArray() == [3, 2, 1])
    }
}
