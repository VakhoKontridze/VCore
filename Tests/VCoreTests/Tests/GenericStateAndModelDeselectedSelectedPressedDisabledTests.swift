//
//  GenericStateAndModelDeselectedSelectedPressedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelDeselectedSelectedPressedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isSelected: false,
                isPressed: false,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isSelected: false,
                isPressed: true,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isSelected: true,
                isPressed: false,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isSelected: true,
                isPressed: true,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.disabled
            ),
            (
                isEnabled: true,
                isSelected: false,
                isPressed: false,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.deselected
            ),
            (
                isEnabled: true,
                isSelected: false,
                isPressed: true,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.pressedDeselected
            ),
            (
                isEnabled: true,
                isSelected: true,
                isPressed: false,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.selected
            ),
            (
                isEnabled: true,
                isSelected: true,
                isPressed: true,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.pressedSelected
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isSelected: Bool,
        isPressed: Bool,
        expectedOutput: GenericState_DeselectedSelectedPressedDisabled
    ) {
        let output: GenericState_DeselectedSelectedPressedDisabled = .init(
            isEnabled: isEnabled,
            isSelected: isSelected,
            isPressed: isPressed
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: GenericState_DeselectedSelectedPressedDisabled.deselected,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.selected
            ),
            (
                input: GenericState_DeselectedSelectedPressedDisabled.selected,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.deselected
            ),
            (
                input: GenericState_DeselectedSelectedPressedDisabled.pressedDeselected,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.selected
            ),
            (
                input: GenericState_DeselectedSelectedPressedDisabled.pressedSelected,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.deselected
            ),
            (
                input: GenericState_DeselectedSelectedPressedDisabled.disabled,
                expectedOutput: GenericState_DeselectedSelectedPressedDisabled.disabled
            )
        ]
    )
    func goesToNextState(
        input: GenericState_DeselectedSelectedPressedDisabled,
        expectedOutput: GenericState_DeselectedSelectedPressedDisabled
    ) {
        var output: GenericState_DeselectedSelectedPressedDisabled = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
