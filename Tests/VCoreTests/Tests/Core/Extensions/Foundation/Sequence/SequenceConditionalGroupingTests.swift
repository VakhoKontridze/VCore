//
//  SequenceConditionalGroupingTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 06.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct SequenceConditionalGroupingTests {
    // MARK: Tests
    @Test
    func groupsElementsByPairwisePredicate() {
        #expect(
            ["Kofi", "Abena", "Efua", "Kweku", "Akosua"].grouped { $0.first == $1.first } ==
            [["Kofi", "Kweku"], ["Abena", "Akosua"], ["Efua"]]
        )
    }

    @Test
    func groupsElementsByKeyPath() {
        #expect(
            ["Kofi", "Abena", "Efua", "Kweku", "Akosua"].grouped(by: \.first) ==
            [["Kofi", "Kweku"], ["Abena", "Akosua"], ["Efua"]]
        )
    }
}
