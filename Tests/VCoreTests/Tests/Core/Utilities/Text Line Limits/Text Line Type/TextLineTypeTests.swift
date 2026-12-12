//
//  TextLineTypeTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VCore

nonisolated struct TextLineTypeTests {
    // MARK: Tests
    @Test
    func readsSingleLineWithoutAlignmentAndWithLimitOfOne() {
        let input: TextLineType = .singleLine

        #expect(input.textAlignment == nil)
        #expect(input.textLineLimitType == .fixed(1))
    }
}
