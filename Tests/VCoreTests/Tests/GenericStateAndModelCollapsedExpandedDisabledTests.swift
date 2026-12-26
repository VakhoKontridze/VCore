//
//  GenericStateAndModelCollapsedExpandedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelCollapsedExpandedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isExpanded: false,
                expectedOutput: GenericState_CollapsedExpandedDisabled.disabled
            ),
            (
                isEnabled: false,
                isExpanded: true,
                expectedOutput: GenericState_CollapsedExpandedDisabled.disabled
            ),
            (
                isEnabled: true,
                isExpanded: false,
                expectedOutput: GenericState_CollapsedExpandedDisabled.collapsed
            ),
            (
                isEnabled: true,
                isExpanded: true,
                expectedOutput: GenericState_CollapsedExpandedDisabled.expanded
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isExpanded: Bool,
        expectedOutput: GenericState_CollapsedExpandedDisabled
    ) {
        let output: GenericState_CollapsedExpandedDisabled = .init(
            isEnabled: isEnabled,
            isExpanded: isExpanded
        )

        #expect(output == expectedOutput)
    }
}
