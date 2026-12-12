//
//  AreEqualWithinToleranceTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 22.01.25.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct AreEqualWithinToleranceTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                tolerance: pow(10, 0), // 1
                expectedOutput: true
            ),
            (
                tolerance: pow(10, -1), // 0.1
                expectedOutput: true
            ),
            (
                tolerance: pow(10, -2), // 0.01
                expectedOutput: true
            ),
            (
                tolerance: pow(10, -3), // 0.001
                expectedOutput: false
            ),
            (
                tolerance: 0, // 0
                expectedOutput: false
            )
        ]
    )
    func comparesValuesWithinTolerance(
        tolerance: Double,
        expectedOutput: Bool
    ) {
        let output: Bool = areEqual(3.14, 3.1415, tolerance: tolerance)

        #expect(output == expectedOutput)
    }
}
