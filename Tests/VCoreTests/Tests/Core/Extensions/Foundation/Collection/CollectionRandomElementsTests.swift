//
//  CollectionRandomElementsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 30.04.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CollectionRandomElementsTests {
    // MARK: Properties
    private let numbers: [Int] = [1, 3, 5, 7, 9]

    // MARK: Tests
    @Test(arguments: 0...5)
    func returnsRequestedNumberOfUniqueElements(count: Int) throws {
        let output: [Int] = try #require(numbers.randomElements(count))

        #expect(output.count == count)
        #expect(output.isUnique)
        #expect(Set(output).isSubset(of: numbers))
    }

    @Test
    func returnsNilWhenCountIsOutOfBounds() {
        #expect(numbers.randomElements(-1) == nil)
        #expect(numbers.randomElements(numbers.count+1) == nil)
    }
}
