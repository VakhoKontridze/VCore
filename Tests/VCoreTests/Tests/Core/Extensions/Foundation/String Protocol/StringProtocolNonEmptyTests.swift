//
//  StringProtocolNonEmptyTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 09.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct StringProtocolNonEmptyTests {
    // MARK: Tests
    @Test
    func detectsEmptyOrWhiteSpaceString() {
        #expect("".isEmptyOrWhiteSpace)
        #expect(" ".isEmptyOrWhiteSpace)
        #expect(!"Lorem Ipsum".isEmptyOrWhiteSpace)
    }

    @Test
    func detectsEmptyWhiteSpaceOrNewLinesString() {
        #expect("".isEmptyWhiteSpaceOrNewLines)
        #expect(" ".isEmptyWhiteSpaceOrNewLines)
        #expect("\n".isEmptyWhiteSpaceOrNewLines)
        #expect(!"Lorem Ipsum".isEmptyWhiteSpaceOrNewLines)
    }

    @Test
    func returnsNilForEmptyString() {
        #expect("".nonEmpty == nil)
        #expect("Lorem Ipsum".nonEmpty == "Lorem Ipsum")
    }

    @Test
    func returnsNilForEmptyOrWhiteSpaceString() {
        #expect("".nonEmptyOrWhiteSpace == nil)
        #expect(" ".nonEmptyOrWhiteSpace == nil)
        #expect("Lorem Ipsum".nonEmptyOrWhiteSpace == "Lorem Ipsum")
    }

    @Test
    func returnsNilForEmptyWhiteSpaceOrNewLinesString() {
        #expect("".nonEmptyWhiteSpaceOrNewLines == nil)
        #expect(" ".nonEmptyWhiteSpaceOrNewLines == nil)
        #expect("\n".nonEmptyWhiteSpaceOrNewLines == nil)
        #expect("Lorem Ipsum".nonEmptyWhiteSpaceOrNewLines == "Lorem Ipsum")
    }
}
