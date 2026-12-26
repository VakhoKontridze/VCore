//
//  CalendarNumberOfDaysInMonthTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CalendarNumberOfDaysInMonthTests {
    // MARK: Properties
    private let calendar: Calendar = .init(identifier: .gregorian)

    // MARK: Tests
    @Test(
        arguments: [
            (
                year: 1_970,
                expectedDayCounts: [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
            ),
            (
                year: 1_972,
                expectedDayCounts: [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
            )
        ]
    )
    func countsDaysOfEveryMonthOfAYear(
        year: Int,
        expectedDayCounts: [Int]
    ) {
        for (index, expectedDayCount) in expectedDayCounts.enumerated() {
            let month: Int = index + 1

            let dayCountFromDate: Int? = calendar
                .date(from: DateComponents(year: year, month: month))
                .flatMap { calendar.numberOfDaysInMonth(date: $0) }

            let dayCountFromComponents: Int? = calendar.numberOfDaysInMonth(year: year, month: month)

            #expect(dayCountFromDate == expectedDayCount)
            #expect(dayCountFromComponents == expectedDayCount)
        }
    }
}
