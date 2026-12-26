//
//  CGPointMovedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.09.23.
//

import CoreGraphics
import Testing
@testable import VCore

nonisolated struct CGPointMovedTests {
    // MARK: Tests
    @Test
    func returnsPointMovedLeft() {
        #expect(CGPoint(x: 3, y: 4).movedLeft(withValue: 1) == CGPoint(x: 2, y: 4))
    }

    @Test
    func movesPointLeft() {
        var point: CGPoint = .init(x: 3, y: 4)
        point.moveLeft(withValue: 1)

        #expect(point == CGPoint(x: 2, y: 4))
    }

    @Test
    func returnsPointMovedRight() {
        #expect(CGPoint(x: 3, y: 4).movedRight(withValue: 1) == CGPoint(x: 4, y: 4))
    }

    @Test
    func movesPointRight() {
        var point: CGPoint = .init(x: 3, y: 4)
        point.moveRight(withValue: 1)

        #expect(point == CGPoint(x: 4, y: 4))
    }

    @Test
    func returnsPointMovedUp() {
        #expect(CGPoint(x: 3, y: 4).movedUp(withValue: 1) == CGPoint(x: 3, y: 3))
    }

    @Test
    func movesPointUp() {
        var point: CGPoint = .init(x: 3, y: 4)
        point.moveUp(withValue: 1)

        #expect(point == CGPoint(x: 3, y: 3))
    }

    @Test
    func returnsPointMovedDown() {
        #expect(CGPoint(x: 3, y: 4).movedDown(withValue: 1) == CGPoint(x: 3, y: 5))
    }

    @Test
    func movesPointDown() {
        var point: CGPoint = .init(x: 3, y: 4)
        point.moveDown(withValue: 1)

        #expect(point == CGPoint(x: 3, y: 5))
    }
}
