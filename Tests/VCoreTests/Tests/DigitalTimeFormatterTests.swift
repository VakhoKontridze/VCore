//
//  DigitalTimeFormatterTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 17.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DigitalTimeFormatterTests {
    // MARK: Tests - Components
    @Test(
        arguments: [
            (
                input: 0,
                expectedOutput: "0:00"
            ),
            (
                input: 1,
                expectedOutput: "0:01"
            ),
            (
                input: 91,
                expectedOutput: "1:31"
            ),
            (
                input: 536,
                expectedOutput: "8:56"
            ),
            (
                input: 2_336,
                expectedOutput: "38:56"
            ),
            (
                input: 7_248,
                expectedOutput: "2:00:48"
            ),
            (
                input: 51_888,
                expectedOutput: "14:24:48"
            ),
            (
                input: 95_048,
                expectedOutput: "1:02:24:08"
            ),
            (
                input: 905_048,
                expectedOutput: "10:11:24:08"
            ),
            (
                input: 8_553_600,
                expectedOutput: "99:00:00:00"
            )
        ]
    )
    func formatsAllComponents(
        input: Int,
        expectedOutput: String
    ) {
        let formatter: DigitalTimeFormatter = .init()

        #expect(formatter.string(from: input) == expectedOutput)
    }

    // MARK: Tests - Delimiter
    @Test
    func usesDelimiter() {
        var formatter: DigitalTimeFormatter = .init()
        formatter.delimiter = " "

        #expect(formatter.string(from: 8_553_600) == "99 00 00 00")
    }

    // MARK: Tests - Digits
    @Test(
        arguments: [
            (
                hourComponentHasTwoDigits: false,
                input: 2_335.6,
                expectedOutput: "38:56"
            ),
            (
                hourComponentHasTwoDigits: false,
                input: 7_247.6,
                expectedOutput: "2:00:48"
            ),
            (
                hourComponentHasTwoDigits: false,
                input: 51_887.6,
                expectedOutput: "14:24:48"
            ),
            (
                hourComponentHasTwoDigits: true,
                input: 2_335.6,
                expectedOutput: "38:56"
            ),
            (
                hourComponentHasTwoDigits: true,
                input: 7_247.6,
                expectedOutput: "02:00:48"
            ),
            (
                hourComponentHasTwoDigits: true,
                input: 51_887.6,
                expectedOutput: "14:24:48"
            )
        ]
    )
    func appliesHourComponentHasTwoDigits(
        hourComponentHasTwoDigits: Bool,
        input: Double,
        expectedOutput: String
    ) {
        var formatter: DigitalTimeFormatter = .init()
        formatter.hourComponentHasTwoDigits = hourComponentHasTwoDigits

        #expect(formatter.string(from: input) == expectedOutput)
    }

    @Test(
        arguments: [
            (
                minuteComponentHasTwoDigits: false,
                input: 1.0,
                expectedOutput: "0:01"
            ),
            (
                minuteComponentHasTwoDigits: false,
                input: 535.6,
                expectedOutput: "8:56"
            ),
            (
                minuteComponentHasTwoDigits: false,
                input: 2_335.6,
                expectedOutput: "38:56"
            ),
            (
                minuteComponentHasTwoDigits: true,
                input: 1.0,
                expectedOutput: "00:01"
            ),
            (
                minuteComponentHasTwoDigits: true,
                input: 535.6,
                expectedOutput: "08:56"
            ),
            (
                minuteComponentHasTwoDigits: true,
                input: 2_335.6,
                expectedOutput: "38:56"
            )
        ]
    )
    func appliesMinuteComponentHasTwoDigits(
        minuteComponentHasTwoDigits: Bool,
        input: Double,
        expectedOutput: String
    ) {
        var formatter: DigitalTimeFormatter = .init()
        formatter.minuteComponentHasTwoDigits = minuteComponentHasTwoDigits

        #expect(formatter.string(from: input) == expectedOutput)
    }

    @Test(
        arguments: [
            (
                secondComponentHasTwoDigits: false,
                minuteComponentIsIncluded: false,
                input: 0,
                expectedOutput: "0"
            ),
            (
                secondComponentHasTwoDigits: false,
                minuteComponentIsIncluded: false,
                input: 1,
                expectedOutput: "1"
            ),
            (
                secondComponentHasTwoDigits: false,
                minuteComponentIsIncluded: false,
                input: 91,
                expectedOutput: "1:31"
            ),
            (
                secondComponentHasTwoDigits: true,
                minuteComponentIsIncluded: true,
                input: 0,
                expectedOutput: "0:00"
            ),
            (
                secondComponentHasTwoDigits: true,
                minuteComponentIsIncluded: true,
                input: 1,
                expectedOutput: "0:01"
            ),
            (
                secondComponentHasTwoDigits: true,
                minuteComponentIsIncluded: true,
                input: 91,
                expectedOutput: "1:31"
            ),
            (
                secondComponentHasTwoDigits: true,
                minuteComponentIsIncluded: false,
                input: 1,
                expectedOutput: "01"
            )
        ]
    )
    func appliesSecondComponentHasTwoDigits(
        secondComponentHasTwoDigits: Bool,
        minuteComponentIsIncluded: Bool,
        input: Int,
        expectedOutput: String
    ) {
        var formatter: DigitalTimeFormatter = .init()
        formatter.secondComponentHasTwoDigits = secondComponentHasTwoDigits
        formatter.minuteComponentIsIncludedIfOnlySecondComponentIsIncluded = minuteComponentIsIncluded

        #expect(formatter.string(from: input) == expectedOutput)
    }

    // MARK: Tests - Misc
    @Test(
        arguments: [
            (
                input: 0,
                expectedOutput: "0:00:00:00"
            ),
            (
                input: 5,
                expectedOutput: "0:00:00:05"
            ),
            (
                input: 61,
                expectedOutput: "0:00:01:01"
            ),
            (
                input: 3_661,
                expectedOutput: "0:01:01:01"
            ),
            (
                input: 90_061,
                expectedOutput: "1:01:01:01"
            )
        ]
    )
    func includesEmptySignificantComponents(
        input: Int,
        expectedOutput: String
    ) {
        var formatter: DigitalTimeFormatter = .init()
        formatter.emptySignificantComponentsAreIncluded = true

        #expect(formatter.string(from: input) == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: 0.0,
                expectedOutput: "00"
            ),
            (
                input: 1.0,
                expectedOutput: "01"
            ),
            (
                input: 91.0,
                expectedOutput: "1:31"
            ),
            (
                input: 2_335.6,
                expectedOutput: "38:56"
            )
        ]
    )
    func leavesOutMinuteComponentWhenOnlySecondComponentIsIncluded(
        input: Double,
        expectedOutput: String
    ) {
        var formatter: DigitalTimeFormatter = .init()
        formatter.minuteComponentIsIncludedIfOnlySecondComponentIsIncluded = false

        #expect(formatter.string(from: input) == expectedOutput)
    }

    // MARK: Tests - Rounding
    @Test(
        arguments: [
            (
                input: 59.4,
                roundingRule: FloatingPointRoundingRule.up,
                expectedOutput: "1:00"
            ),
            (
                input: 59.4,
                roundingRule: FloatingPointRoundingRule.down,
                expectedOutput: "0:59"
            ),
            (
                input: 59.5,
                roundingRule: FloatingPointRoundingRule.toNearestOrAwayFromZero,
                expectedOutput: "1:00"
            ),
            (
                input: 59.4,
                roundingRule: FloatingPointRoundingRule.toNearestOrAwayFromZero,
                expectedOutput: "0:59"
            )
        ]
    )
    func roundsSecondsWithRule(
        input: Double,
        roundingRule: FloatingPointRoundingRule,
        expectedOutput: String
    ) {
        let formatter: DigitalTimeFormatter = .init()

        #expect(formatter.string(from: input, roundingRule: roundingRule) == expectedOutput)
    }

    // MARK: Tests - Invalid Input
    @Test
    func returnsNilForNegativeSeconds() {
        let formatter: DigitalTimeFormatter = .init()

        #expect(formatter.string(from: -1) == nil)
        #expect(formatter.string(from: -1.5) == nil)
    }

    @Test(
        arguments: [
            Double.nan,
            Double.infinity,
            -Double.infinity,
            1e30
        ]
    )
    func returnsNilForSecondsThatAreNotRepresentable(input: Double) {
        let formatter: DigitalTimeFormatter = .init()

        #expect(formatter.string(from: input) == nil)
    }
}
