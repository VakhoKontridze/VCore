//
//  TextLineLimitType.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 14.08.22.
//

import SwiftUI

/// Model that represents line limit type.
nonisolated public struct TextLineLimitType: Equatable, Sendable {
    // MARK: Properties
    let storage: Storage

    // MARK: Initializers
    private init(_ storage: Storage) {
        self.storage = storage
    }

    /// No line limit.
    public static var none: Self {
        .init(.none)
    }

    /// Fixed line limit.
    public static func fixed(_ lineLimit: Int?) -> Self {
        .init(.fixed(lineLimit: lineLimit))
    }

    /// Fixed line limit with reserved space.
    public static func fixed(_ lineLimit: Int, reservesSpace: Bool) -> Self {
        .init(
            .fixedSpaceReserved(lineLimit: lineLimit, reservesSpace: reservesSpace)
        )
    }

    /// Partial range (through) line limit.
    public static func partialRangeThrough(_ range: PartialRangeThrough<Int>) -> Self {
        .init(.partialRangeThrough(range: range))
    }

    /// Partial range (from) line limit.
    public static func partialRangeFrom(_ range: PartialRangeFrom<Int>) -> Self {
        .init(.partialRangeFrom(range: range))
    }

    /// Closed range line limit.
    public static func closedRange(_ range: ClosedRange<Int>) -> Self {
        .init(.closedRange(range: range))
    }

    // MARK: Types
    nonisolated enum Storage: Equatable {
        // MARK: Cases
        case none
        case fixed(lineLimit: Int?)
        case fixedSpaceReserved(lineLimit: Int, reservesSpace: Bool)
        //case partialRangeUpTo(range: PartialRangeUpTo<Int>) // Not supported natively
        case partialRangeThrough(range: PartialRangeThrough<Int>)
        case partialRangeFrom(range: PartialRangeFrom<Int>)
        //case range(range: Range<Int>) // Not supported natively
        case closedRange(range: ClosedRange<Int>)

        // MARK: Equatable
        static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.none, .none): true
            case (.none, .fixed): false
            case (.none, .fixedSpaceReserved): false
            case (.none, .partialRangeThrough): false
            case (.none, .partialRangeFrom): false
            case (.none, .closedRange): false
            case (.fixed, .none): false
            case (.fixed(let lhs), .fixed(let rhs)): lhs == rhs
            case (.fixed, .fixedSpaceReserved): false
            case (.fixed, .partialRangeThrough): false
            case (.fixed, .partialRangeFrom): false
            case (.fixed, .closedRange): false
            case (.fixedSpaceReserved, .none): false
            case (.fixedSpaceReserved, .fixed): false
            case (.fixedSpaceReserved(let lhsLimit, let lhsReserves), .fixedSpaceReserved(let rhsLimit, let rhsReserves)): (lhsLimit, lhsReserves) == (rhsLimit, rhsReserves)
            case (.fixedSpaceReserved, .partialRangeThrough): false
            case (.fixedSpaceReserved, .partialRangeFrom): false
            case (.fixedSpaceReserved, .closedRange): false
            case (.partialRangeThrough, .none): false
            case (.partialRangeThrough, .fixed): false
            case (.partialRangeThrough, .fixedSpaceReserved): false
            case (.partialRangeThrough(let lhs), .partialRangeThrough(let rhs)): lhs.upperBound == rhs.upperBound
            case (.partialRangeThrough, .partialRangeFrom): false
            case (.partialRangeThrough, .closedRange): false
            case (.partialRangeFrom, .none): false
            case (.partialRangeFrom, .fixed): false
            case (.partialRangeFrom, .fixedSpaceReserved): false
            case (.partialRangeFrom, .partialRangeThrough): false
            case (.partialRangeFrom(let lhs), .partialRangeFrom(let rhs)): lhs.lowerBound == rhs.lowerBound
            case (.partialRangeFrom, .closedRange): false
            case (.closedRange, .none): false
            case (.closedRange, .fixed): false
            case (.closedRange, .fixedSpaceReserved): false
            case (.closedRange, .partialRangeThrough): false
            case (.closedRange, .partialRangeFrom): false
            case (.closedRange(let lhs), .closedRange(let rhs)): lhs == rhs
            }
        }
    }
}
