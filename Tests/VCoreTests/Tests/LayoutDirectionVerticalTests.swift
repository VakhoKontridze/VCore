//
//  LayoutDirectionVerticalTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
import VCore

nonisolated struct LayoutDirectionVerticalTests {
    // MARK: Tests
    @Test(arguments: LayoutDirectionVertical.allCases)
    func mapsToEdgeSetThatHoldsOnlyItsEdge(input: LayoutDirectionVertical) {
        let output: Edge.Set = input.toEdgeSet

        #expect(output == Edge.Set(input.toEdge))
    }
}
