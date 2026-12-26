//
//  CGSizeInitWithDimensionTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 09.05.22.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGSizeInitWithDimensionTests {
    // MARK: Tests
    @Test
    func createsSquareSize() {
        #expect(CGSize(dimension: 100) == CGSize(width: 100, height: 100))
    }
}
