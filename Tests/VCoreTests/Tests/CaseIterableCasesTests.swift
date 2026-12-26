//
//  CaseIterableCasesTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 24.05.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CaseIterableCasesTests {
    // MARK: Tests
    @Test
    func returnsCaseAtOffset() {
        #expect(CardinalDirection.east.aCase(offsetBy: -2) == nil)
        #expect(CardinalDirection.east.aCase(offsetBy: -1) == .north)
        #expect(CardinalDirection.east.aCase(offsetBy: 0) == .east)
        #expect(CardinalDirection.east.aCase(offsetBy: 1) == .south)
        #expect(CardinalDirection.east.aCase(offsetBy: 2) == .west)
        #expect(CardinalDirection.east.aCase(offsetBy: 3) == nil)
    }

    @Test
    func returnsPreviousCase() {
        #expect(CardinalDirection.east.previousCase == .north)
        #expect(CardinalDirection.north.previousCase == nil)
    }

    @Test
    func returnsNextCase() {
        #expect(CardinalDirection.south.nextCase == .west)
        #expect(CardinalDirection.west.nextCase == nil)
    }

    // MARK: Types
    nonisolated private enum CardinalDirection: CaseIterable {
        case north
        case east
        case south
        case west
    }
}
