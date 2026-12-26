//
//  CollectionNonEmptyTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 17.11.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CollectionNonEmptyTests {
    // MARK: Tests
    @Test
    func returnsNilWhenEmptyAndTheCollectionOtherwise() {
        #expect([Int]().nonEmpty == nil)
        #expect([1, 2, 3].nonEmpty == [1, 2, 3])
    }
}
