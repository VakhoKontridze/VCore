//
//  NumericNonZeroTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 26.11.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct NumericNonZeroTests {
    // MARK: Tests
    @Test
    func returnsNilForZeroAndNumberOtherwise() {
        #expect(0.nonZero == nil)
        #expect(1.nonZero == 1)
    }
}
