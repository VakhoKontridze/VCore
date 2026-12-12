//
//  PaginatedDataStateTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/10/26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct PaginatedDataStateTests {
    // MARK: Tests - Content Gate
    @Test
    func contentGateIsIdleBeforeAnyLoad() {
        let state: State = .init()

        #expect(state.contentGate.toName() == .idle)
        #expect(state.isPaginationEnabled)
    }

    @Test
    func contentGateIsLoadingWhileCursorIsUnknown() {
        var state: State = .init()
        state.nextPageState = .loading

        #expect(state.contentGate.toName() == .loading)
    }

    @Test
    func contentGateIsSuccessWhileRowsExist() {
        var state: State = .init()
        state.success = [1, 2]
        state.cursorState = .value("a")

        state.nextPageState = .loading
        #expect(state.contentGate.success == [1, 2])
        #expect(state.isPaginationEnabled)
        #expect(state.isNextPageSpinnerVisible)

        state.nextPageState = .failure(MessageError())
        #expect(state.contentGate.success == [1, 2])
        #expect(!state.isPaginationEnabled)
        #expect(!state.isNextPageSpinnerVisible)

        state.nextPageState = .idle
        #expect(state.isPaginationEnabled)
        #expect(!state.isNextPageSpinnerVisible)
    }

    @Test
    func contentGateIsEmptySuccessForEmptyList() {
        var state: State = .init()
        state.cursorState = .value(nil)

        #expect(state.contentGate.success == [])
        #expect(!state.isPaginationEnabled)
        #expect(!state.isNextPageSpinnerVisible)
    }

    @Test
    func paginationLoaderIsHiddenAtEndOfList() {
        var state: State = .init()
        state.success = [1, 2]
        state.cursorState = .value(nil)
        state.nextPageState = .loading

        #expect(!state.isPaginationEnabled)
        #expect(!state.isNextPageSpinnerVisible)
    }

    @Test
    func contentGateIsFailureOnlyWhenEmpty() {
        var state: State = .init()
        state.nextPageState = .failure(MessageError())

        #expect(state.contentGate.toName() == .failure)
    }

    // MARK: Tests - Footer
    @Test(arguments: Self.nextPageStatusRows)
    private func showsNextPageStatusWhileMoreRowsCanLoad(
        cursorState: State.CursorState,
        nextPageState: State.NextPageState,
        expectedIsVisible: Bool
    ) {
        var state: State = .init()
        state.cursorState = cursorState
        state.nextPageState = nextPageState

        #expect(state.isNextPageStatusVisible == expectedIsVisible)
    }

    // MARK: Tests - Reset
    @Test
    func resetClearsSelectedParts() {
        var state: State = .init()
        state.success = [1]
        state.fetchSource = 0
        state.cursorState = .value("a")
        state.nextPageState = .loading
        state.total = 10

        state.reset(resetSuccess: false, resetTotal: false)

        #expect(state.success == [1])
        #expect(state.fetchSource == nil)
        #expect(state.cursorState == .unknown)
        #expect(state.nextPageState.toName() == .idle)
        #expect(state.total == 10)
    }

    // MARK: Fixtures
    private static let nextPageStatusRows: [
        (
            cursorState: State.CursorState,
            nextPageState: State.NextPageState,
            expectedIsVisible: Bool
        )
    ] = [
        (
            cursorState: .unknown,
            nextPageState: .idle,
            expectedIsVisible: false
        ),
        (
            cursorState: .unknown,
            nextPageState: .loading,
            expectedIsVisible: true
        ),
        (
            cursorState: .unknown,
            nextPageState: .failure(MessageError()),
            expectedIsVisible: true
        ),
        (
            cursorState: .value("a"),
            nextPageState: .idle,
            expectedIsVisible: false
        ),
        (
            cursorState: .value("a"),
            nextPageState: .failure(MessageError()),
            expectedIsVisible: true
        ),
        (
            cursorState: .value(nil),
            nextPageState: .loading,
            expectedIsVisible: false
        )
    ]

    // MARK: Types
    private typealias State = PaginatedDataState<Int, any Error, Int, String>
}
