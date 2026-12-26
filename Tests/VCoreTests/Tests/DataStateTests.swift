//
//  DataStateTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DataStateTests {
    // MARK: Tests - Mutate
    @Test
    func mutatesValueInPlaceAndReturnsTransform() {
        var state: DataState<[Int], any Error> = .success([1])

        let count: Int? = state.mutate { value in
            value.append(2)

            return value.count
        }

        #expect(count == 2)
        #expect(state.success == [1, 2])
    }

    @Test(arguments: Self.statesWithoutSuccess)
    func skipsMutationOutsideSuccess(state: DataState<[Int], any Error>) {
        var mutatedState: DataState<[Int], any Error> = state

        let count: Int? = mutatedState.mutate { value in
            value.append(2)

            return value.count
        }

        #expect(count == nil)
        #expect(mutatedState.toName() == state.toName())
    }

    // MARK: Tests - Aggregate
    @Test(arguments: Self.aggregatedStates)
    func aggregatesFailureOverLoadingOverIdleOverSuccess(
        first: DataState<Int, any Error>,
        second: DataState<String, any Error>,
        expectedName: String
    ) {
        let output: DataState<(Int, String), AggregateError> = .aggregate(first, second)

        #expect(String(describing: output.toName()) == expectedName)
    }

    @Test
    func aggregatesEveryValueIntoTuple() throws {
        let output: DataState<(Int, String), AggregateError> = .aggregate(
            DataState<Int, any Error>.success(1),
            DataState<String, any Error>.success("a")
        )

        let (first, second): (Int, String) = try #require(output.success)

        #expect(first == 1)
        #expect(second == "a")
    }

    @Test
    func aggregatesEveryFailureIntoOneError() {
        let output: DataState<(Int, String), AggregateError> = .aggregate(
            DataState<Int, any Error>.failure(MessageError("Failed to load plan")),
            DataState<String, any Error>.failure(MessageError("Failed to load profile"))
        )

        guard case .failure(let error) = output else {
            Issue.record("Expected a failure")
            return
        }

        #expect(error.description == "Failed to load plan. Failed to load profile.")
    }

    // MARK: Fixtures
    private static let aggregatedStates: [
        (
            first: DataState<Int, any Error>,
            second: DataState<String, any Error>,
            expectedName: String
        )
    ] = [
        (
            first: .failure(MessageError()),
            second: .loading,
            expectedName: "failure"
        ),
        (
            first: .loading,
            second: .failure(MessageError()),
            expectedName: "failure"
        ),
        (
            first: .loading,
            second: .idle,
            expectedName: "loading"
        ),
        (
            first: .idle,
            second: .loading,
            expectedName: "loading"
        ),
        (
            first: .idle,
            second: .success("a"),
            expectedName: "idle"
        ),
        (
            first: .success(1),
            second: .idle,
            expectedName: "idle"
        ),
        (
            first: .success(1),
            second: .success("a"),
            expectedName: "success"
        )
    ]

    private static let statesWithoutSuccess: [DataState<[Int], any Error>] = [
        .idle,
        .loading,
        .failure(MessageError())
    ]
}
