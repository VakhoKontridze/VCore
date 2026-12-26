//
//  DateAgeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DateAgeTests {
    // MARK: Tests
    @Test
    func returnsNilForDateAfterNow() throws {
        let now: Date = try Self.date(year: 2_000, month: 6, day: 15)
        let birthDate: Date = try #require(Self.calendar.date(byAdding: .second, value: 1, to: now))

        #expect(birthDate.age(inCalendar: Self.calendar, now: now) == nil)
    }

    @Test
    func returnsZeroForDateEqualToNow() throws {
        let now: Date = try Self.date(year: 2_000, month: 6, day: 15)

        #expect(now.age(inCalendar: Self.calendar, now: now) == 0)
    }

    @Test
    func countsFullYearsSinceBirth() throws {
        let birthDate: Date = try Self.date(year: 1_970, month: 6, day: 15)
        let now: Date = try Self.date(year: 2_000, month: 6, day: 15)

        #expect(birthDate.age(inCalendar: Self.calendar, now: now) == 30)
    }

    @Test
    func doesNotCountUnfinishedYear() throws {
        let birthDate: Date = try Self.date(year: 1_970, month: 6, day: 16)
        let now: Date = try Self.date(year: 2_000, month: 6, day: 15)

        #expect(birthDate.age(inCalendar: Self.calendar, now: now) == 29)
    }

    // MARK: Fixtures
    private static let calendar: Calendar = .init(identifier: .gregorian)

    private static func date(
        year: Int,
        month: Int,
        day: Int
    ) throws -> Date {
        try #require(
            calendar.date(
                from: DateComponents(year: year, month: month, day: day)
            )
        )
    }
}
