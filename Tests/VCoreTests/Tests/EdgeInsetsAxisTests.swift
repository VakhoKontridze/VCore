//
//  EdgeInsetsAxisTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct EdgeInsetsAxisTests {
    // MARK: Tests - Insets
    @Test
    func insetsBothAxes() {
        #expect(
            EdgeInsetsAxis(horizontal: 1, vertical: 2).insetBy(inset: 10) ==
            EdgeInsetsAxis(horizontal: 11, vertical: 12)
        )
    }

    @Test
    func insetsHorizontalAxis() {
        #expect(
            EdgeInsetsAxis(horizontal: 1, vertical: 2).insetBy(horizontal: 10) ==
            EdgeInsetsAxis(horizontal: 11, vertical: 2)
        )
    }

    @Test
    func insetsVerticalAxis() {
        #expect(
            EdgeInsetsAxis(horizontal: 1, vertical: 2).insetBy(vertical: 10) ==
            EdgeInsetsAxis(horizontal: 1, vertical: 12)
        )
    }

    // MARK: Tests - Operators
    @Test
    func addsInsets() {
        #expect(
            EdgeInsetsAxis(horizontal: 1, vertical: 2) +
            EdgeInsetsAxis(horizontal: 3, vertical: 4) ==
            EdgeInsetsAxis(horizontal: 4, vertical: 6)
        )
    }

    @Test
    func addsInsetsInPlace() {
        var insets: EdgeInsetsAxis = .init(horizontal: 1, vertical: 2)
        insets += EdgeInsetsAxis(horizontal: 3, vertical: 4)

        #expect(insets == EdgeInsetsAxis(horizontal: 4, vertical: 6))
    }

    @Test
    func subtractsInsets() {
        #expect(
            EdgeInsetsAxis(horizontal: 1, vertical: 2) -
            EdgeInsetsAxis(horizontal: 3, vertical: 4) ==
            EdgeInsetsAxis(horizontal: -2, vertical: -2)
        )
    }

    @Test
    func subtractsInsetsInPlace() {
        var insets: EdgeInsetsAxis = .init(horizontal: 1, vertical: 2)
        insets -= EdgeInsetsAxis(horizontal: 3, vertical: 4)

        #expect(insets == EdgeInsetsAxis(horizontal: -2, vertical: -2))
    }
}
