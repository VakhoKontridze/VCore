//
//  ClosedRangeInitWithBoundsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.08.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ClosedRangeInitWithBoundsTests {
    // MARK: Tests
    @Test
    func createsRangeFromBounds() {
        #expect(ClosedRange(lower: 1, upper: 10) == 1...10)
    }
}
