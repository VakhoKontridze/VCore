//
//  PaginatedDataState.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/10/26.
//

import Foundation

/// State of a cursor-based list that is fetched page by page.
///
/// `PaginatedDataStateLoader` drives it for a SwiftUI list.
/// A `View` switches over `contentGate` for the list, and reads `isNextPageSpinnerVisible` or `isNextPageStatusVisible` for its footer.
nonisolated public struct PaginatedDataState<Element, Failure, Source, Cursor> {
    // MARK: Properties
    /// Loaded rows.
    public var success: [Element] = []

    /// Source of the latest fetch.
    public var fetchSource: Source?

    /// Cursor state.
    public var cursorState: CursorState = .unknown

    /// Next page state.
    public var nextPageState: NextPageState = .idle

    /// Total number of rows, if known.
    public var total: Int?

    // MARK: Properties - Derived
    /// Indicates if next page spinner is visible.
    public var isNextPageSpinnerVisible: Bool {
        isPaginationEnabled_CursorState &&
        nextPageState.toName() == .loading
    }

    /// Indicates if next page status is visible.
    ///
    /// A single row shows either the spinner or the failure's retry, as the retry is then the only way to resume pagination.
    public var isNextPageStatusVisible: Bool {
        isPaginationEnabled_CursorState &&
        nextPageState.toName() != .idle
    }

    /// Indicates if pagination is enabled.
    public var isPaginationEnabled: Bool {
        isPaginationEnabled_CursorState &&
        isPaginationEnabled_NextPageState
    }

    private var isPaginationEnabled_CursorState: Bool {
        switch cursorState {
        case .value(let cursor): cursor != nil
        case .unknown: true
        }
    }

    private var isPaginationEnabled_NextPageState: Bool {
        switch nextPageState {
        case .idle: true
        case .loading: true
        case .failure: false
        }
    }

    /// `DataState` of the list's content.
    ///
    /// Loaded rows win over a failed or loading later page, so a failure only replaces the content when nothing is shown.
    public var contentGate: DataState<[Element], Failure> {
        if !success.isEmpty {
            return .success(success)
        }

        if case .failure(let error) = nextPageState {
            return .failure(error)
        }

        switch cursorState {
        case .value:
            return .success(success)

        case .unknown:
            switch nextPageState {
            case .idle: return .idle
            case .loading: return .loading
            case .failure(let error): return .failure(error)
            }
        }
    }

    // MARK: Initializers
    /// Initializes `PaginatedDataState`.
    public init() {}

    // MARK: Mutating
    /// Resets selected parts of the state.
    public mutating func reset(
        resetSuccess: Bool = true,
        resetSource: Bool = true,
        resetCursor: Bool = true,
        resetNextPageState: Bool = true,
        resetTotal: Bool = true
    ) {
        if resetSuccess { success = [] }
        if resetSource { fetchSource = nil }
        if resetCursor { cursorState = .unknown }
        if resetNextPageState { nextPageState = .idle }
        if resetTotal { total = nil }
    }

    // MARK: Types
    /// Cursor state.
    nonisolated public enum CursorState {
        // MARK: Cases
        /// Cursor of the next page. `nil` marks the end of the list.
        case value(Cursor?)

        /// No page is loaded yet.
        case unknown

        // MARK: Properties
        /// Cursor of the next page, if present.
        public var cursor: Cursor? {
            switch self {
            case .value(let cursor): cursor
            case .unknown: nil
            }
        }

        var isUnknown: Bool {
            if case .unknown = self {
                true
            } else {
                false
            }
        }
    }

    /// Next page state.
    @CaseNameGeneration
    nonisolated public enum NextPageState {
        /// Next page isn't loading.
        case idle

        /// Next page is loading.
        case loading

        /// Next page failed to load.
        case failure(Failure)
    }
}

nonisolated extension PaginatedDataState: Equatable where Element: Equatable, Failure: Equatable, Source: Equatable, Cursor: Equatable {}
nonisolated extension PaginatedDataState: Hashable where Element: Hashable, Failure: Hashable, Source: Hashable, Cursor: Hashable {}
nonisolated extension PaginatedDataState: Sendable where Element: Sendable, Failure: Sendable, Source: Sendable, Cursor: Sendable {}

nonisolated extension PaginatedDataState.CursorState: Equatable where Cursor: Equatable {}
nonisolated extension PaginatedDataState.CursorState: Hashable where Cursor: Hashable {}
nonisolated extension PaginatedDataState.CursorState: Sendable where Cursor: Sendable {}

nonisolated extension PaginatedDataState.NextPageState: Equatable where Failure: Equatable {}
nonisolated extension PaginatedDataState.NextPageState: Hashable where Failure: Hashable {}
nonisolated extension PaginatedDataState.NextPageState: Sendable where Failure: Sendable {}
