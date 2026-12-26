//
//  DecimalDataUnitTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.07.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DecimalDataUnitTests {
    // MARK: Tests
    @Test
    func convertsBetweenUnitsOfSameSystem() {
        #expect(
            DecimalDataUnit.convert(5, .GB, to: .MB) ==
            5_000
        )

        #expect(
            DecimalDataUnit.convert(5_000, .MB, to: .GB) ==
            5
        )
    }

    @Test
    func convertsToUnitOfOtherSystem() {
        #expect(
            areEqual(
                DecimalDataUnit.convert(5, .GB, to: BinaryDataUnit.MiB),
                4_768.37158,
                tolerance: pow(10, -5)
            )
        )

        #expect(
            areEqual(
                DecimalDataUnit.convert(5_000, .MB, to: BinaryDataUnit.GiB),
                4.65661,
                tolerance: pow(10, -5)
            )
        )
    }

    @Test
    func convertsDecimalBytesOfDouble() {
        #expect(
            5_000_000.decimalBytesConverted(to: .MB) ==
            5
        )
    }
}
