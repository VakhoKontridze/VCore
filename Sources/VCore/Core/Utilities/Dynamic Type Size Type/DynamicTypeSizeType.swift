//
//  DynamicTypeSizeType.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 09.07.24.
//

public import SwiftUI

/// Model that represents `DynamicTypeSize`.
nonisolated public struct DynamicTypeSizeType: Equatable, Sendable {
    // MARK: Properties
    let storage: Storage

    // MARK: Initializers
    private init(_ storage: Storage) {
        self.storage = storage
    }

    /// Fixed `DynamicTypeSize`.
    public static func fixed(_ size: DynamicTypeSize) -> Self {
        self.init(
            .fixed(size: size)
        )
    }

    /// Partial range (up to) `DynamicTypeSize`.
    public static func partialRangeUpTo(_ range: PartialRangeUpTo<DynamicTypeSize>) -> Self {
        self.init(
            .partialRangeUpTo(range: range)
        )
    }

    /// Partial range (through) `DynamicTypeSize`.
    public static func partialRangeThrough(_ range: PartialRangeThrough<DynamicTypeSize>) -> Self {
        self.init(
            .partialRangeThrough(range: range)
        )
    }

    /// Partial range (from) `DynamicTypeSize`.
    public static func partialRangeFrom(_ range: PartialRangeFrom<DynamicTypeSize>) -> Self {
        self.init(
            .partialRangeFrom(range: range)
        )
    }

    /// Range `DynamicTypeSize`.
    public static func range(_ range: Range<DynamicTypeSize>) -> Self {
        self.init(
            .range(range: range)
        )
    }

    /// Closed range `DynamicTypeSize`.
    public static func closedRange(_ range: ClosedRange<DynamicTypeSize>) -> Self {
        self.init(
            .closedRange(range: range)
        )
    }

    // MARK: Types
    nonisolated enum Storage: Equatable {
        // MARK: Cases
        case fixed(size: DynamicTypeSize)
        case partialRangeUpTo(range: PartialRangeUpTo<DynamicTypeSize>)
        case partialRangeThrough(range: PartialRangeThrough<DynamicTypeSize>)
        case partialRangeFrom(range: PartialRangeFrom<DynamicTypeSize>)
        case range(range: Range<DynamicTypeSize>)
        case closedRange(range: ClosedRange<DynamicTypeSize>)

        // MARK: Equatable
        static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.fixed(let lhs), .fixed(let rhs)): lhs == rhs
            case (.fixed, .partialRangeUpTo): false
            case (.fixed, .partialRangeThrough): false
            case (.fixed, .partialRangeFrom): false
            case (.fixed, .range): false
            case (.fixed, .closedRange): false
            case (.partialRangeUpTo, .fixed): false
            case (.partialRangeUpTo(let lhs), .partialRangeUpTo(let rhs)): lhs.upperBound == rhs.upperBound
            case (.partialRangeUpTo, .partialRangeThrough): false
            case (.partialRangeUpTo, .partialRangeFrom): false
            case (.partialRangeUpTo, .range): false
            case (.partialRangeUpTo, .closedRange): false
            case (.partialRangeThrough, .fixed): false
            case (.partialRangeThrough, .partialRangeUpTo): false
            case (.partialRangeThrough(let lhs), .partialRangeThrough(let rhs)): lhs.upperBound == rhs.upperBound
            case (.partialRangeThrough, .partialRangeFrom): false
            case (.partialRangeThrough, .range): false
            case (.partialRangeThrough, .closedRange): false
            case (.partialRangeFrom, .fixed): false
            case (.partialRangeFrom, .partialRangeUpTo): false
            case (.partialRangeFrom, .partialRangeThrough): false
            case (.partialRangeFrom(let lhs), .partialRangeFrom(let rhs)): lhs.lowerBound == rhs.lowerBound
            case (.partialRangeFrom, .range): false
            case (.partialRangeFrom, .closedRange): false
            case (.range, .fixed): false
            case (.range, .partialRangeUpTo): false
            case (.range, .partialRangeThrough): false
            case (.range, .partialRangeFrom): false
            case (.range(let lhs), .range(let rhs)): lhs == rhs
            case (.range, .closedRange): false
            case (.closedRange, .fixed): false
            case (.closedRange, .partialRangeUpTo): false
            case (.closedRange, .partialRangeThrough): false
            case (.closedRange, .partialRangeFrom): false
            case (.closedRange, .range): false
            case (.closedRange(let lhs), .closedRange(let rhs)): lhs == rhs
            }
        }
    }
}
