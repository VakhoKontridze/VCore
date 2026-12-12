//
//  SetInsertSequenceTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 18.12.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct SetInsertSequenceTests {
    // MARK: Tests
    @Test
    func insertsEveryElementOfSequence() {
        var set: Set<Int> = [1, 2]
        set.insert(contentsOf: [3, 4])

        #expect(set == [1, 2, 3, 4])
    }
}
