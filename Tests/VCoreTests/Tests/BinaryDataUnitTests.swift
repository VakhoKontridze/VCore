//
//  BinaryDataUnitTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.07.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct BinaryDataUnitTests {
    // MARK: Tests
    @Test
    func convertsBetweenUnitsOfSameSystem() {
        #expect(
            BinaryDataUnit.convert(5, .GiB, to: .MiB) ==
            5_120
        )

        #expect(
            BinaryDataUnit.convert(5_120, .MiB, to: .GiB) ==
            5
        )
    }

    @Test
    func convertsToUnitOfOtherSystem() {
        #expect(
            areEqual(
                BinaryDataUnit.convert(5, .GiB, to: DecimalDataUnit.MB),
                5_368.70912,
                tolerance: pow(10, -5)
            )
        )

        #expect(
            areEqual(
                BinaryDataUnit.convert(5_000, .MiB, to: DecimalDataUnit.GB),
                5.24288,
                tolerance: pow(10, -5)
            )
        )
    }

    @Test
    func convertsBinaryBytesOfDouble() {
        #expect(
            areEqual(
                5_000_000.binaryBytesConverted(to: .MiB),
                4.76837,
                tolerance: pow(10, -5)
            )
        )
    }
}
