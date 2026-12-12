//
//  Date+Age.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 01.05.22.
//

public import Foundation

nonisolated extension Date {
    /// Returns age as `Int` from given date to current time, or to `now`.
    ///
    ///     let age: Int? = birthDate.age()
    ///
    public func age(
        inCalendar calendar: Calendar = .current,
        now: Date = .now
    ) -> Int? {
        guard now >= self else { return nil }

        return calendar.dateComponents([.year], from: self, to: now).year
    }
}
