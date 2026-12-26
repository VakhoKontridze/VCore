//
//  RangeInitWithBoundsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 02.07.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct RangeInitWithBoundsTests {
    // MARK: Tests
    @Test
    func createsRangeFromBounds() {
        #expect(Range(lower: 1, upper: 10) == 1..<10)
    }
}
