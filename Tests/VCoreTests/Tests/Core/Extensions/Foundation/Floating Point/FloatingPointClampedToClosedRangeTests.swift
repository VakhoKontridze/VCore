//
//  FloatingPointClampedToClosedRangeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct FloatingPointClampedToClosedRangeTests {
    // MARK: Tests - Closed Range
    @Test
    func returnsNumberClampedToClosedRange() {
        #expect(0.0.clamped(to: 1...10) == 1)
        #expect(5.0.clamped(to: 1...10) == 5)
        #expect(11.0.clamped(to: 1...10) == 10)
    }

    @Test(
        arguments: [
            (
                input: 0.0,
                expectedOutput: 1.0
            ),
            (
                input: 5.0,
                expectedOutput: 5.0
            ),
            (
                input: 11.0,
                expectedOutput: 10.0
            )
        ]
    )
    func clampsNumberToClosedRange(
        input: Double,
        expectedOutput: Double
    ) {
        var output: Double = input
        output.clamp(to: 1...10)

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Closed Range with Step
    @Test
    func returnsNumberClampedToClosedRangeWithStep() {
        #expect(0.0.clamped(to: 1...10, step: 3) == 1)
        #expect(5.0.clamped(to: 1...10, step: 3) == 4)
        #expect(11.0.clamped(to: 1...10, step: 3) == 10)
    }

    @Test(
        arguments: [
            (
                input: 0.0,
                expectedOutput: 1.0
            ),
            (
                input: 5.0,
                expectedOutput: 4.0
            ),
            (
                input: 11.0,
                expectedOutput: 10.0
            )
        ]
    )
    func clampsNumberToClosedRangeWithStep(
        input: Double,
        expectedOutput: Double
    ) {
        var output: Double = input
        output.clamp(to: 1...10, step: 3)

        #expect(output == expectedOutput)
    }
}
