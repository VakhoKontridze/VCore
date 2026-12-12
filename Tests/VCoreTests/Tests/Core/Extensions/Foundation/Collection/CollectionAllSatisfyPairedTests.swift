//
//  CollectionAllSatisfyPairedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 21.02.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CollectionAllSatisfyPairedTests {
    // MARK: Tests
    @Test
    func comparesEveryPairOfArrayElements() {
        let array: [Int] = [1, 2, 3]

        #expect(!array.allSatisfy { abs($0 - $1) <= 1 })
        #expect(array.allSatisfy { abs($0 - $1) <= 2 })
    }

    @Test
    func comparesEveryPairOfSetElements() {
        let set: Set<Int> = [1, 2, 3]

        #expect(!set.allSatisfy { abs($0 - $1) <= 1 })
        #expect(set.allSatisfy { abs($0 - $1) <= 2 })
    }

    @Test
    func comparesEveryPairOfDictionaryElements() {
        let dictionary: [Int: Int] = [1: 1, 2: 2, 3: 3]

        #expect(!dictionary.allSatisfy { abs($0.value - $1.value) <= 1 })
        #expect(dictionary.allSatisfy { abs($0.value - $1.value) <= 2 })
    }
}
