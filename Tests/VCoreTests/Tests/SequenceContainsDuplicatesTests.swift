//
//  SequenceContainsDuplicatesTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 23.01.24.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct SequenceContainsDuplicatesTests {
    // MARK: Tests
    @Test
    func detectsRepeatedElements() {
        #expect(![1, 3, 5].containsDuplicates)
        #expect([1, 1, 3, 5].containsDuplicates)
    }
}
