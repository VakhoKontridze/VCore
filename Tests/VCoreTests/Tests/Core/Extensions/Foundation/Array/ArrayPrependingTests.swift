//
//  ArrayPrependingTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 04.07.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ArrayPrependingTests {
    // MARK: Tests
    @Test
    func returnsArrayWithPrependedElement() {
        #expect([2, 3].prepending(1) == [1, 2, 3])
        #expect([Int]().prepending(1) == [1])
    }

    @Test
    func returnsArrayWithPrependedElements() {
        #expect([3, 4].prepending(contentsOf: [1, 2]) == [1, 2, 3, 4])
        #expect([3, 4].prepending(contentsOf: 1...2) == [1, 2, 3, 4])
        #expect([3, 4].prepending(contentsOf: [Int]()) == [3, 4])
        #expect([Int]().prepending(contentsOf: [1, 2]) == [1, 2])
    }
}
