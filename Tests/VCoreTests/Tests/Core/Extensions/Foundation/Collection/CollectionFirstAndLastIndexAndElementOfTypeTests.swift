//
//  CollectionFirstAndLastIndexAndElementOfTypeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.08.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CollectionFirstAndLastIndexAndElementOfTypeTests {
    // MARK: Properties
    private let array: [any P] = [
        S1(value: 1),
        S1(value: 2),
        S2(value: 3),
        S2(value: 4),
        S1(value: 5),
        S1(value: 6)
    ]

    // MARK: Tests
    @Test
    func findsFirstIndexAndElementOfType() {
        let output: (index: Int, element: S1)? = array.firstIndexAndElement(ofType: S1.self)

        #expect(output?.index == 0)
        #expect(output?.element.value == 1)
    }

    @Test
    func findsFirstIndexAndElementOfTypeSatisfyingPredicate() {
        let output: (index: Int, element: S1)? = array.firstIndexAndElement(ofType: S1.self) { $0.value > 1 }

        #expect(output?.index == 1)
        #expect(output?.element.value == 2)
    }

    @Test
    func findsLastIndexAndElementOfType() {
        let output: (index: Int, element: S1)? = array.lastIndexAndElement(ofType: S1.self)

        #expect(output?.index == 5)
        #expect(output?.element.value == 6)
    }

    @Test
    func findsLastIndexAndElementOfTypeSatisfyingPredicate() {
        let output: (index: Int, element: S1)? = array.lastIndexAndElement(ofType: S1.self) { $0.value < 6 }

        #expect(output?.index == 4)
        #expect(output?.element.value == 5)
    }

    // MARK: Types
    nonisolated private protocol P {
        var value: Int { get }
    }

    nonisolated private struct S1: P {
        let value: Int
    }

    nonisolated private struct S2: P {
        let value: Int
    }
}
