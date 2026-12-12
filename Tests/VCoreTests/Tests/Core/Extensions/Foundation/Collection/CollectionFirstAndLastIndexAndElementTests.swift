//
//  CollectionFirstAndLastIndexAndElementTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CollectionFirstAndLastIndexAndElementTests {
    // MARK: Properties
    private let numbers: [Int] = [1, 3, 5, 7]

    // MARK: Tests
    @Test
    func returnsNilWhenNoElementSatisfiesPredicateFromTheStart() {
        #expect(numbers.firstIndexAndElement { $0 == 0 } == nil)
    }

    @Test
    func findsFirstIndexAndElementSatisfyingPredicate() {
        let output: (index: Int, element: Int)? = numbers.firstIndexAndElement { $0 * $0 >= 10 }

        #expect(output?.index == 2)
        #expect(output?.element == 5)
    }

    @Test
    func returnsNilWhenNoElementSatisfiesPredicateFromTheEnd() {
        #expect(numbers.lastIndexAndElement { $0 == 0 } == nil)
    }

    @Test
    func findsLastIndexAndElementSatisfyingPredicate() {
        let output: (index: Int, element: Int)? = numbers.lastIndexAndElement { $0 * $0 >= 10 }

        #expect(output?.index == 3)
        #expect(output?.element == 7)
    }
}
