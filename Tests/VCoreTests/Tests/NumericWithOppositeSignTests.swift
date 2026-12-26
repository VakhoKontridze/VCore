//
//  NumericWithOppositeSignTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct NumericWithOppositeSignTests {
    // MARK: Tests
    @Test
    func keepsSignWhenNotOpposite() {
        #expect(10.withOppositeSign(false) == 10)
    }

    @Test
    func flipsSignWhenOpposite() {
        #expect(10.withOppositeSign(true) == -10)
    }

    @Test
    func flipsSignByDefault() {
        #expect(10.withOppositeSign() == -10)
    }
}
