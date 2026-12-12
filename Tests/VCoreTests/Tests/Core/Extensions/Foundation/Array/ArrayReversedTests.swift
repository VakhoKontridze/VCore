//
//  ArrayReversedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ArrayReversedTests {
    // MARK: Tests
    @Test
    func returnsSameOrderWhenNotReversed() {
        #expect([1, 2, 3].reversed(false) == [1, 2, 3])
    }

    @Test
    func keepsOrderWhenNotReversing() {
        var array: [Int] = [1, 2, 3]
        array.reverse(false)

        #expect(array == [1, 2, 3])
    }

    @Test
    func returnsReversedOrderWhenReversed() {
        #expect([1, 2, 3].reversed(true) == [3, 2, 1])
    }

    @Test
    func reversesOrderWhenReversing() {
        var array: [Int] = [1, 2, 3]
        array.reverse(true)

        #expect(array == [3, 2, 1])
    }
}
