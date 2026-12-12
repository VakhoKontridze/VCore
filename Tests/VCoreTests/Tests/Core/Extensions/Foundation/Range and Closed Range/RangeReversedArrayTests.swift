//
//  RangeReversedArrayTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct RangeReversedArrayTests {
    // MARK: Tests
    @Test
    func keepsOrderWhenNotReversed() {
        #expect((1..<4).reversedArray(false) == [1, 2, 3])
    }

    @Test
    func reversesOrderWhenReversed() {
        #expect((1..<4).reversedArray(true) == [3, 2, 1])
    }

    @Test
    func reversesOrderByDefault() {
        #expect((1..<4).reversedArray() == [3, 2, 1])
    }
}
