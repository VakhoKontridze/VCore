//
//  ResultNoSuccessNoFailureTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 08.06.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ResultNoSuccessNoFailureTests {
    // MARK: Properties
    private let successResult: ResultNoSuccessNoFailure = .success
    private let failureResult: ResultNoSuccessNoFailure = .failure

    // MARK: Tests
    @Test
    func comparesResultsForEquality() {
        #expect(failureResult == failureResult)
        #expect(failureResult != successResult)
        #expect(successResult != failureResult)
        #expect(successResult == successResult)
    }
}
