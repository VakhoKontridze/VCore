//
//  ResultNoSuccessTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 08.06.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ResultNoSuccessTests {
    // MARK: Properties
    private let successResult: ResultNoSuccess<TestError> = .success
    private let failureResult: ResultNoSuccess<TestError> = .failure(.a)
    private let modifiedFailureResult: ResultNoSuccess<TestError> = .failure(.b)

    // MARK: Tests
    @Test
    func mapsErrorAndKeepsSuccess() {
        #expect(successResult.mapError { _ in .b } == successResult)
        #expect(failureResult.mapError { _ in .b } == modifiedFailureResult)
    }

    @Test
    func flatMapsErrorAndKeepsSuccess() {
        #expect(successResult.flatMapError { _ in .success } == successResult)
        #expect(successResult.flatMapError { _ in .failure(.b) } == successResult)
        #expect(failureResult.flatMapError { _ in .success } == successResult)
        #expect(failureResult.flatMapError { _ in .failure(.b) } == modifiedFailureResult)
    }

    @Test
    func comparesResultsForEquality() {
        #expect(failureResult == failureResult)
        #expect(failureResult != successResult)
        #expect(successResult != failureResult)
        #expect(successResult == successResult)

        #expect(failureResult != modifiedFailureResult)
    }

    // MARK: Types
    @MemberwiseInitializable(accessLevelModifier: .private)
    nonisolated private struct TestError: BaseErrorProtocol {
        // MARK: Properties
        static let domain: String = "com.vakhtang-kontridze.vcore.tests.result-no-success"
        let code: Int
        let description: String

        // MARK: Initializers
        static var a: Self {
            .init(code: 1, description: "A")
        }

        static var b: Self {
            .init(code: 2, description: "B")
        }
    }
}
