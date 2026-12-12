//
//  TextLineLimitTypeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct TextLineLimitTypeTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                lhs: TextLineLimitType.none,
                rhs: TextLineLimitType.none,
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.none,
                rhs: TextLineLimitType.fixed(nil),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.none,
                rhs: TextLineLimitType.fixed(1),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.fixed(3),
                rhs: TextLineLimitType.fixed(3),
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.fixed(3),
                rhs: TextLineLimitType.fixed(4),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.fixed(nil),
                rhs: TextLineLimitType.fixed(nil),
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.fixed(nil),
                rhs: TextLineLimitType.fixed(1),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.fixed(3, reservesSpace: true),
                rhs: TextLineLimitType.fixed(3, reservesSpace: true),
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.fixed(3, reservesSpace: true),
                rhs: TextLineLimitType.fixed(3, reservesSpace: false),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.fixed(3, reservesSpace: true),
                rhs: TextLineLimitType.fixed(4, reservesSpace: true),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.fixed(3, reservesSpace: true),
                rhs: TextLineLimitType.fixed(3),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.partialRangeThrough(...3),
                rhs: TextLineLimitType.partialRangeThrough(...3),
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.partialRangeThrough(...3),
                rhs: TextLineLimitType.partialRangeThrough(...4),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.partialRangeThrough(...3),
                rhs: TextLineLimitType.partialRangeFrom(3...),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.partialRangeFrom(3...),
                rhs: TextLineLimitType.partialRangeFrom(3...),
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.partialRangeFrom(3...),
                rhs: TextLineLimitType.partialRangeFrom(4...),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.closedRange(1...3),
                rhs: TextLineLimitType.closedRange(1...3),
                expectedOutput: true
            ),
            (
                lhs: TextLineLimitType.closedRange(1...3),
                rhs: TextLineLimitType.closedRange(1...4),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.closedRange(1...3),
                rhs: TextLineLimitType.closedRange(2...3),
                expectedOutput: false
            ),
            (
                lhs: TextLineLimitType.closedRange(1...3),
                rhs: TextLineLimitType.partialRangeThrough(...3),
                expectedOutput: false
            )
        ]
    )
    func comparesForEquality(
        lhs: TextLineLimitType,
        rhs: TextLineLimitType,
        expectedOutput: Bool
    ) {
        #expect((lhs == rhs) == expectedOutput)
        #expect((rhs == lhs) == expectedOutput)
    }
}
