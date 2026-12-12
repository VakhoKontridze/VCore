//
//  CollectionEnumeratedArrayTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 05.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct CollectionEnumeratedArrayTests {
    // MARK: Tests
    @Test
    func pairsEveryElementWithItsOffset() throws {
        let characters: [String] = ["A", "B", "C"]
        let enumeratedCharacters: [(offset: Int, element: String)] = characters.enumeratedArray()

        for (i, element) in characters.enumerated() {
            let enumeratedCharacter: (offset: Int, element: String) = try #require(enumeratedCharacters[safe: i])

            #expect(enumeratedCharacter.offset == i)
            #expect(enumeratedCharacter.element == element)
        }
    }
}
