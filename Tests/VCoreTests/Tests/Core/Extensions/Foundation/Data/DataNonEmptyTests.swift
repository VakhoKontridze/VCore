//
//  DataNonEmptyTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 03.09.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DataNonEmptyTests {
    // MARK: Tests
    @Test
    func returnsNilWhenEmpty() {
        #expect(Data().nonEmpty == nil)
    }

    @Test
    func returnsDataWhenNotEmpty() throws {
        let data: Data = try #require(
            "data".data(using: .utf8)
        )

        #expect(data.nonEmpty != nil)
    }
}
