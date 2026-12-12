//
//  DynamicTypeSizeTypeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VCore

nonisolated struct DynamicTypeSizeTypeTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                lhs: DynamicTypeSizeType.fixed(.large),
                rhs: DynamicTypeSizeType.fixed(.large),
                expectedOutput: true
            ),
            (
                lhs: DynamicTypeSizeType.fixed(.large),
                rhs: DynamicTypeSizeType.fixed(.xLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.fixed(.large),
                rhs: DynamicTypeSizeType.partialRangeUpTo(..<DynamicTypeSize.large),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeUpTo(..<DynamicTypeSize.large),
                rhs: DynamicTypeSizeType.partialRangeUpTo(..<DynamicTypeSize.large),
                expectedOutput: true
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeUpTo(..<DynamicTypeSize.large),
                rhs: DynamicTypeSizeType.partialRangeUpTo(..<DynamicTypeSize.xLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeUpTo(..<DynamicTypeSize.large),
                rhs: DynamicTypeSizeType.partialRangeThrough(...DynamicTypeSize.large),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeThrough(...DynamicTypeSize.large),
                rhs: DynamicTypeSizeType.partialRangeThrough(...DynamicTypeSize.large),
                expectedOutput: true
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeThrough(...DynamicTypeSize.large),
                rhs: DynamicTypeSizeType.partialRangeThrough(...DynamicTypeSize.xLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeThrough(...DynamicTypeSize.large),
                rhs: DynamicTypeSizeType.partialRangeFrom(DynamicTypeSize.large...),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeFrom(DynamicTypeSize.large...),
                rhs: DynamicTypeSizeType.partialRangeFrom(DynamicTypeSize.large...),
                expectedOutput: true
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeFrom(DynamicTypeSize.large...),
                rhs: DynamicTypeSizeType.partialRangeFrom(DynamicTypeSize.xLarge...),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.partialRangeFrom(DynamicTypeSize.large...),
                rhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xxLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xxLarge),
                expectedOutput: true
            ),
            (
                lhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.range(DynamicTypeSize.small..<DynamicTypeSize.xxLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.range(DynamicTypeSize.large..<DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.closedRange(DynamicTypeSize.large...DynamicTypeSize.xxLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.closedRange(DynamicTypeSize.large...DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.closedRange(DynamicTypeSize.large...DynamicTypeSize.xxLarge),
                expectedOutput: true
            ),
            (
                lhs: DynamicTypeSizeType.closedRange(DynamicTypeSize.large...DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.closedRange(DynamicTypeSize.large...DynamicTypeSize.xLarge),
                expectedOutput: false
            ),
            (
                lhs: DynamicTypeSizeType.closedRange(DynamicTypeSize.large...DynamicTypeSize.xxLarge),
                rhs: DynamicTypeSizeType.fixed(.large),
                expectedOutput: false
            )
        ]
    )
    func comparesForEquality(
        lhs: DynamicTypeSizeType,
        rhs: DynamicTypeSizeType,
        expectedOutput: Bool
    ) {
        #expect((lhs == rhs) == expectedOutput)
        #expect((rhs == lhs) == expectedOutput)
    }
}
