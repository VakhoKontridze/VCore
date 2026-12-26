//
//  GenericStateAndModelDeselectedSelectedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelDeselectedSelectedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isSelected: false,
                expectedOutput: GenericState_DeselectedSelectedDisabled.disabled
            ),
            (
                isEnabled: false,
                isSelected: true,
                expectedOutput: GenericState_DeselectedSelectedDisabled.disabled
            ),
            (
                isEnabled: true,
                isSelected: false,
                expectedOutput: GenericState_DeselectedSelectedDisabled.deselected
            ),
            (
                isEnabled: true,
                isSelected: true,
                expectedOutput: GenericState_DeselectedSelectedDisabled.selected
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isSelected: Bool,
        expectedOutput: GenericState_DeselectedSelectedDisabled
    ) {
        let output: GenericState_DeselectedSelectedDisabled = .init(
            isEnabled: isEnabled,
            isSelected: isSelected
        )

        #expect(output == expectedOutput)
    }
}
