//
//  BinaryIntegerClampedToRangeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct BinaryIntegerClampedToRangeTests {
    // MARK: Tests - Range
    @Test
    func returnsNumberClampedToRange() {
        #expect(0.clamped(to: 1..<11) == 1)
        #expect(5.clamped(to: 1..<11) == 5)
        #expect(11.clamped(to: 1..<11) == 10)
    }

    @Test(
        arguments: [
            (
                input: 0,
                expectedOutput: 1
            ),
            (
                input: 5,
                expectedOutput: 5
            ),
            (
                input: 11,
                expectedOutput: 10
            )
        ]
    )
    func clampsNumberToRange(
        input: Int,
        expectedOutput: Int
    ) {
        var output: Int = input
        output.clamp(to: 1..<11)

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Range with Step
    @Test
    func returnsNumberClampedToRangeWithStep() {
        #expect(0.clamped(to: 1..<11, step: 3) == 1)
        #expect(5.clamped(to: 1..<11, step: 3) == 4)
        #expect(11.clamped(to: 1..<11, step: 3) == 10)
    }

    @Test(
        arguments: [
            (
                input: 0,
                expectedOutput: 1
            ),
            (
                input: 5,
                expectedOutput: 4
            ),
            (
                input: 11,
                expectedOutput: 10
            )
        ]
    )
    func clampsNumberToRangeWithStep(
        input: Int,
        expectedOutput: Int
    ) {
        var output: Int = input
        output.clamp(to: 1..<11, step: 3)

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Closed Range
    @Test
    func returnsNumberClampedToClosedRange() {
        #expect(0.clamped(to: 1...10) == 1)
        #expect(5.clamped(to: 1...10) == 5)
        #expect(11.clamped(to: 1...10) == 10)
    }

    @Test(
        arguments: [
            (
                input: 0,
                expectedOutput: 1
            ),
            (
                input: 5,
                expectedOutput: 5
            ),
            (
                input: 11,
                expectedOutput: 10
            )
        ]
    )
    func clampsNumberToClosedRange(
        input: Int,
        expectedOutput: Int
    ) {
        var output: Int = input
        output.clamp(to: 1...10)

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Closed Range with Step
    @Test
    func returnsNumberClampedToClosedRangeWithStep() {
        #expect(0.clamped(to: 1...10, step: 3) == 1)
        #expect(5.clamped(to: 1...10, step: 3) == 4)
        #expect(11.clamped(to: 1...10, step: 3) == 10)
    }

    @Test(
        arguments: [
            (
                input: 0,
                expectedOutput: 1
            ),
            (
                input: 5,
                expectedOutput: 4
            ),
            (
                input: 11,
                expectedOutput: 10
            )
        ]
    )
    func clampsNumberToClosedRangeWithStep(
        input: Int,
        expectedOutput: Int
    ) {
        var output: Int = input
        output.clamp(to: 1...10, step: 3)

        #expect(output == expectedOutput)
    }
}
