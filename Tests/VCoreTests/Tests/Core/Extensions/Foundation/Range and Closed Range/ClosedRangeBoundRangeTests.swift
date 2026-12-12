//
//  ClosedRangeBoundRangeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ClosedRangeBoundRangeTests {
    // MARK: Tests
    @Test
    func measuresDistanceBetweenBounds() {
        #expect((3...10).boundRange == 7)
    }
}
