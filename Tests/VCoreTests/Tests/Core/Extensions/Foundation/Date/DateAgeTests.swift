//
//  DateAgeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.05.22.
//

import Foundation
import Testing
@testable import VCore

@Suite
nonisolated struct DateAgeTests {
    // MARK: Properties
    private let calendar: Calendar = .init(identifier: .gregorian)

    // MARK: Tests
    @Test
    func testInvalidDate() throws {
        let birthDate: Date = try #require(
            calendar.date(
                byAdding: .second,
                value: 1,
                to: Date()
            )
        )

        #expect(birthDate.age(inCalendar: calendar) == nil)
    }

    @Test
    func testValidDate() throws {
        let birthDate: Date = try #require(
            calendar.date(
                from: DateComponents(year: 1_970, month: 1, day: 1)
            )
        )

        #expect(birthDate.age(inCalendar: calendar) != nil)
    }
}
