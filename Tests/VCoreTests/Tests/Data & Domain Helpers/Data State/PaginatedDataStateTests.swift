//
//  PaginatedDataStateTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/10/26.
//

import Foundation
import Testing
@testable import VCore

struct PaginatedDataStateTests {
    // MARK: Tests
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

        state.nextPageState = .failure(TestError())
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
        state.nextPageState = .failure(TestError())

        #expect(state.contentGate.toName() == .failure)
    }

    @Test
    func resetClearsSelectedParts() {
        var state: State = .init()
        state.success = [1]
        state.fetchSource = 0
        state.cursorState = .value("a")
        state.nextPageState = .loading
        state.total = 10

        state.reset(
            resetSuccess: false,
            resetTotal: false
        )

        #expect(state.success == [1])
        #expect(state.fetchSource == nil)
        #expect(state.cursorState == .unknown)
        #expect(state.nextPageState.toName() == .idle)
        #expect(state.total == 10)
    }

    // MARK: Types
    private typealias State = PaginatedDataState<Int, any Error, Int, String>

    nonisolated private struct TestError: BaseErrorProtocol {
        static let domain: String = "com.vakhtang-kontridze.vcore.tests.test"
        let code: Int = 1
        var description: String { "Test error" }
    }
}
