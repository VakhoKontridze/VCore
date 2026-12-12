//
//  DigitalTimeFormatter.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/12/21.
//

import Foundation

/// Digital time formatter that formats seconds to day, hour, minute, and second format.
///
/// Formatter can be customized by setting flags to change behavior, such as component visibility or delimiter.
///
///     let formatter: DigitalTimeFormatter = .init()
///
///     formatter.string(from: 0) // "0:00"
///     formatter.string(from: 1) // "0:01"
///     formatter.string(from: 91) // "1:31"
///     formatter.string(from: 536) // "8:56"
///     formatter.string(from: 2336) // "38:56"
///     formatter.string(from: 7248) // "2:00:48"
///     formatter.string(from: 51888) // "14:24:48"
///     formatter.string(from: 95048) // "1:02:24:08"
///     formatter.string(from: 905048) // "10:11:24:08"
///     formatter.string(from: 8553600) // "99:00:00:00"
///
nonisolated public struct DigitalTimeFormatter: Sendable {
    // MARK: Properties - Delimiter
    /// Component delimiter.
    public var delimiter: String = ":"

    // MARK: Properties - Digits
    /// Indicates if hour component has two digits, if it's the most significant component.
    public var hourComponentHasTwoDigits: Bool = false

    /// Indicates if minute component has two digits, if it's the most significant component.
    public var minuteComponentHasTwoDigits: Bool = false

    /// Indicates if second component has two digits, if it's the most significant component.
    ///
    /// `minuteComponentIsIncludedIfOnlySecondComponentIsIncluded` must be set to false.
    public var secondComponentHasTwoDigits: Bool = true

    // MARK: Properties - Misc
    /// Indicates if empty significant components are included.
    ///
    /// For instance, if hour, minute, and second components are present, and hour is `0`, `"MM:SS"` will be used instead of `"00:MM:SS"` if set to `false`.
    public var emptySignificantComponentsAreIncluded: Bool = false

    /// Indicates if minute component is visible if only second component exists.
    public var minuteComponentIsIncludedIfOnlySecondComponentIsIncluded: Bool = true

    // MARK: Initializers
    /// Initializes `DigitalTimeFormatter`.
    public init() {}

    // MARK: Formatting
    /// Returns `String` from seconds with specified format.
    ///
    /// Returns `nil` for negative seconds.
    public func string(from seconds: Int) -> String? {
        guard seconds >= 0 else { return nil }

        let (d, h, m, s): (Int, Int, Int, Int) = timeComponents(seconds: seconds)

        if d > 0 {
            return String(
                format: "%lld\(delimiter)%02lld\(delimiter)%02lld\(delimiter)%02lld",
                d, h, m, s
            )

        } else if h > 0 {
            if emptySignificantComponentsAreIncluded {
                return String(
                    format: "0\(delimiter)%02lld\(delimiter)%02lld\(delimiter)%02lld",
                    h, m, s
                )

            } else if hourComponentHasTwoDigits {
                return String(
                    format: "%02lld\(delimiter)%02lld\(delimiter)%02lld",
                    h, m, s
                )

            } else {
                return String(
                    format: "%lld\(delimiter)%02lld\(delimiter)%02lld",
                    h, m, s
                )
            }

        } else if m > 0 {
            if emptySignificantComponentsAreIncluded {
                return String(
                    format: "0\(delimiter)00\(delimiter)%02lld\(delimiter)%02lld",
                    m, s
                )

            } else if minuteComponentHasTwoDigits {
                return String(
                    format: "%02lld\(delimiter)%02lld",
                    m, s
                )

            } else {
                return String(
                    format: "%lld\(delimiter)%02lld",
                    m, s
                )
            }

        } else {
            // if seconds >= 0 { // Checked at the top
            if emptySignificantComponentsAreIncluded {
                return String(
                    format: "0\(delimiter)00\(delimiter)00\(delimiter)%02lld",
                    s
                )

            } else if minuteComponentIsIncludedIfOnlySecondComponentIsIncluded {
                if minuteComponentHasTwoDigits {
                    return String(
                        format: "00\(delimiter)%02lld",
                        s
                    )

                } else {
                    return String(
                        format: "0\(delimiter)%02lld",
                        s
                    )
                }

            } else if secondComponentHasTwoDigits {
                return String(
                    format: "%02lld",
                    s
                )

            } else {
                return String(
                    format: "%lld",
                    s
                )
            }
        }
    }

    /// Returns `String` from seconds with specified format.
    ///
    /// Returns `nil` for negative seconds, and for seconds that aren't finite, or don't fit in `Int`.
    public func string(
        from seconds: Double,
        roundingRule: FloatingPointRoundingRule = .up
    ) -> String? {
        guard let seconds: Int = .init(exactly: seconds.rounded(roundingRule)) else { return nil }

        return string(from: seconds)
    }

    // MARK: Helpers
    private func timeComponents(seconds: Int) -> (d: Int, h: Int, m: Int, s: Int) {
        let d: Int = seconds / 86_400
        let h: Int = (seconds % 86_400) / 3_600
        let m: Int = (seconds % 3_600) / 60
        let s: Int = seconds % 60

        return (d, h, m, s)
    }
}
