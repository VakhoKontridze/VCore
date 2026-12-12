//
//  DoubleRoundedWithPrecisionTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 13.07.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DoubleRoundedWithPrecisionTests {
    // MARK: Tests
    @Test
    func returnsValueRoundedToFractions() {
        #expect(3.1415.rounded(fractions: 0) == 3)
        #expect(3.1415.rounded(fractions: 1) == 3.1)
        #expect(3.1415.rounded(fractions: 2) == 3.14)
        #expect(3.1415.rounded(fractions: 3) == 3.142)
        #expect(3.1415.rounded(fractions: 4) == 3.1415)
        #expect(3.1415.rounded(fractions: 5) == 3.1415)
    }

    @Test(
        arguments: [
            (
                fractions: 0,
                expectedOutput: 3.0
            ),
            (
                fractions: 1,
                expectedOutput: 3.1
            ),
            (
                fractions: 2,
                expectedOutput: 3.14
            ),
            (
                fractions: 3,
                expectedOutput: 3.142
            ),
            (
                fractions: 4,
                expectedOutput: 3.1415
            ),
            (
                fractions: 5,
                expectedOutput: 3.1415
            )
        ]
    )
    func roundsValueToFractions(
        fractions: Int,
        expectedOutput: Double
    ) {
        var output: Double = 3.1415
        output.round(fractions: fractions)

        #expect(output == expectedOutput)
    }
}
