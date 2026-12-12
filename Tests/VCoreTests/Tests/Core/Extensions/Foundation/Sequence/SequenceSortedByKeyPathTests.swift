//
//  SequenceSortedByKeyPathTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct SequenceSortedByKeyPathTests {
    // MARK: Properties
    private let array: [City] = [
        City(name: "London"),
        City(name: "Paris"),
        City(name: "New York")
    ]

    private let sortedArray: [City] = [
        City(name: "London"),
        City(name: "New York"),
        City(name: "Paris")
    ]

    // MARK: Tests
    @Test
    func returnsElementsSortedByKeyPath() {
        #expect(array.sorted(by: \.name) == sortedArray)
    }

    @Test
    func sortsElementsByKeyPath() {
        var array: [City] = array
        array.sort(by: \.name)

        #expect(array == sortedArray)
    }

    // MARK: Types
    nonisolated private struct City: Equatable {
        let name: String
    }
}
