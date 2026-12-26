//
//  ComparableClampedToClosedRangeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 22/10/26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ComparableClampedToClosedRangeTests {
    // MARK: Tests - Closed Range
    @Test
    func returnsValueClampedToClosedRange() {
        #expect("a".clamped(to: "b"..."d") == "b")
        #expect("c".clamped(to: "b"..."d") == "c")
        #expect("e".clamped(to: "b"..."d") == "d")
    }

    @Test(
        arguments: [
            (
                input: "a",
                expectedOutput: "b"
            ),
            (
                input: "c",
                expectedOutput: "c"
            ),
            (
                input: "e",
                expectedOutput: "d"
            )
        ]
    )
    func clampsValueToClosedRange(
        input: String,
        expectedOutput: String
    ) {
        var output: String = input
        output.clamp(to: "b"..."d")

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Min and Max
    @Test
    func returnsValueClampedToMinAndMax() {
        #expect("a".clamped(min: "b", max: "d") == "b")
        #expect("c".clamped(min: "b", max: "d") == "c")
        #expect("e".clamped(min: "b", max: "d") == "d")
    }

    @Test(
        arguments: [
            (
                input: "a",
                expectedOutput: "b"
            ),
            (
                input: "c",
                expectedOutput: "c"
            ),
            (
                input: "e",
                expectedOutput: "d"
            )
        ]
    )
    func clampsValueToMinAndMax(
        input: String,
        expectedOutput: String
    ) {
        var output: String = input
        output.clamp(min: "b", max: "d")

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Generic
    @Test
    func clampsValuesOfDifferentTypesInGenericContext() {
        func clamped<Value>(_ value: Value, to range: ClosedRange<Value>) -> Value
            where Value: Comparable
        {
            value.clamped(to: range)
        }

        let int: Int = 0
        let double: Double = 5.5
        let string: String = "e"

        #expect(clamped(int, to: 1...10) == 1)
        #expect(clamped(double, to: 1...10) == 5.5)
        #expect(clamped(string, to: "b"..."d") == "d")
    }
}
