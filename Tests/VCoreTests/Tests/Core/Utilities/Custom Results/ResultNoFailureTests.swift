//
//  ResultNoFailureTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 08.06.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ResultNoFailureTests {
    // MARK: Properties
    private let successResult: ResultNoFailure<Int> = .success(10)
    private let modifiedSuccessResult: ResultNoFailure<Int> = .success(11)
    private let failureResult: ResultNoFailure<Int> = .failure

    // MARK: Tests
    @Test
    func mapsSuccessAndKeepsFailure() {
        #expect(successResult.map { $0 + 1 } == modifiedSuccessResult)
        #expect(failureResult.map { $0 + 1 } == failureResult)
    }

    @Test
    func flatMapsSuccessAndKeepsFailure() {
        #expect(successResult.flatMap { .success($0 + 1) } == modifiedSuccessResult)
        #expect(successResult.flatMap { _ in .failure } == failureResult)
        #expect(failureResult.flatMap { .success($0 + 1) } == failureResult)
        #expect(failureResult.flatMap { _ in .failure } == failureResult)
    }

    @Test
    func readsSuccessValue() throws {
        #expect(try successResult.get() == 10)
    }

    @Test
    func throwsCastingErrorWhenReadingFailure() {
        #expect(throws: CastingError(from: "ResultNoFailure", to: "Int")) {
            try failureResult.get()
        }
    }

    @Test
    func comparesResultsForEquality() {
        #expect(failureResult == failureResult)
        #expect(failureResult != successResult)
        #expect(successResult != failureResult)
        #expect(successResult == successResult)

        #expect(successResult != modifiedSuccessResult)
    }
}
