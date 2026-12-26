//
//  KeyPathEqualityAndComparisonTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 18.06.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct KeyPathEqualityAndComparisonTests {
    // MARK: Tests
    @Test
    func comparesEqualityByKeyPaths() {
        #expect(
            isEqual(
                Object(),
                to: Object(),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            !isEqual(
                Object(),
                to: Object(c: 1),
                by: \.a, \.b, \.c
            )
        )
    }

    @Test
    func comparesLessThanByKeyPaths() {
        #expect(
            isLess(
                Object(),
                than: Object(c: 1),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            !isLess(
                Object(),
                than: Object(),
                by: \.a, \.b, \.c
            )
        )
    }

    @Test
    func comparesLessThanOrEqualByKeyPaths() {
        #expect(
            isLessThanOrEqual(
                Object(),
                to: Object(c: 1),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            isLessThanOrEqual(
                Object(),
                to: Object(),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            !isLessThanOrEqual(
                Object(),
                to: Object(c: -1),
                by: \.a, \.b, \.c
            )
        )
    }

    @Test
    func comparesGreaterThanByKeyPaths() {
        #expect(
            isGreater(
                Object(),
                than: Object(c: -1),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            !isGreater(
                Object(),
                than: Object(),
                by: \.a, \.b, \.c
            )
        )
    }

    @Test
    func comparesGreaterThanOrEqualByKeyPaths() {
        #expect(
            isGreaterThanOrEqual(
                Object(),
                to: Object(c: -1),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            isGreaterThanOrEqual(
                Object(),
                to: Object(),
                by: \.a, \.b, \.c
            )
        )

        #expect(
            !isGreaterThanOrEqual(
                Object(),
                to: Object(c: 1),
                by: \.a, \.b, \.c
            )
        )
    }

    // MARK: Types
    nonisolated private struct Object {
        var a: Int = 0
        var b: Int = 0
        var c: Int = 0
    }
}
