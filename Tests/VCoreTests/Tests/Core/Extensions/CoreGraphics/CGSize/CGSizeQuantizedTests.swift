//
//  CGSizeQuantizedTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGSizeQuantizedTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: CGSize(width: 50, height: 50),
                expectedOutput: CGSize(width: 48, height: 48)
            ),
            (
                input: CGSize(width: 100, height: 100),
                expectedOutput: CGSize(width: 96, height: 96)
            ),
            (
                input: CGSize(width: 600, height: 600),
                expectedOutput: CGSize(width: 608, height: 608)
            ),
            (
                input: CGSize(width: 200, height: 100),
                expectedOutput: CGSize(width: 208, height: 104)
            ),
            (
                input: CGSize(width: 100, height: 200),
                expectedOutput: CGSize(width: 104, height: 208)
            ),
            (
                input: CGSize(width: 600, height: 300),
                expectedOutput: CGSize(width: 608, height: 304)
            )
        ]
    )
    func snapsLongerSideToStepOfItsBucket(
        input: CGSize,
        expectedOutput: CGSize
    ) {
        #expect(input.quantized() == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: CGSize(width: 0, height: 10),
                expectedOutput: CGSize(width: 0, height: 10)
            ),
            (
                input: CGSize(width: 10, height: 0),
                expectedOutput: CGSize(width: 10, height: 0)
            ),
            (
                input: CGSize(width: -5, height: 10),
                expectedOutput: CGSize(width: -5, height: 10)
            ),
            (
                input: CGSize(width: 10, height: -5),
                expectedOutput: CGSize(width: 10, height: -5)
            )
        ]
    )
    func passesNonPositiveSizeThrough(
        input: CGSize,
        expectedOutput: CGSize
    ) {
        #expect(input.quantized() == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: CGSize(width: 3, height: 2),
                expectedOutput: CGSize(width: 8, height: 5)
            ),
            (
                input: CGSize(width: 1, height: 1),
                expectedOutput: CGSize(width: 8, height: 8)
            ),
            (
                input: CGSize(width: 2, height: 3),
                expectedOutput: CGSize(width: 5, height: 8)
            ),
            (
                input: CGSize(width: 1_000, height: 0.1),
                expectedOutput: CGSize(width: 992, height: 1)
            ),
            (
                input: CGSize(width: 0.1, height: 1_000),
                expectedOutput: CGSize(width: 1, height: 992)
            )
        ]
    )
    func neverRoundsPositiveSideToZero(
        input: CGSize,
        expectedOutput: CGSize
    ) {
        #expect(input.quantized() == expectedOutput)
    }

    @Test
    func keepsTinySizesDistinct() {
        #expect(CGSize(width: 3, height: 2).quantized() != CGSize(width: 1, height: 1).quantized())
    }
}
