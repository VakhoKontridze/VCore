//
//  DateComponentTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.05.22.
//

import Foundation
import Testing
@testable import VCore

@Suite
nonisolated struct DateComponentTests {
    // MARK: Properties
    private let calendar: Calendar = .init(identifier: .gregorian)

    // MARK: Tests
    @Test
    func testComponent() throws {
        let dateComponents: DateComponents = .init(year: 1_970, month: 1, day: 1)

        let date: Date = try #require(calendar.date(from: dateComponents))

        #expect(date.component(.year, inCalendar: calendar) == dateComponents.year)
        #expect(date.component(.month, inCalendar: calendar) == dateComponents.month)
        #expect(date.component(.day, inCalendar: calendar) == dateComponents.day)
    }

    @Test
    func testComponents() throws {
        let dateComponents: DateComponents = .init(year: 1_970, month: 1, day: 1)

        let date: Date = try #require(calendar.date(from: dateComponents))

        #expect(
            date.components([.year, .month, .day], inCalendar: calendar) ==
            dateComponents
        )
    }
}
