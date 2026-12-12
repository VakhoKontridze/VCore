//
//  GenericStateAndModelOffOnIndeterminatePressedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnIndeterminatePressedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.off,
                isPressed: false,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.off,
                isPressed: true,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.on,
                isPressed: false,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.on,
                isPressed: true,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.indeterminate,
                isPressed: false,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.indeterminate,
                isPressed: true,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.off,
                isPressed: false,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.off
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.off,
                isPressed: true,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.pressedOff
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.on,
                isPressed: false,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.on
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.on,
                isPressed: true,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.pressedOn
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.indeterminate,
                isPressed: false,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.indeterminate
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.indeterminate,
                isPressed: true,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.pressedIndeterminate
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        state: GenericState_OffOnIndeterminate,
        isPressed: Bool,
        expectedOutput: GenericState_OffOnIndeterminatePressedDisabled
    ) {
        let output: GenericState_OffOnIndeterminatePressedDisabled = .init(
            isEnabled: isEnabled,
            state: state,
            isPressed: isPressed
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.off,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.on,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.off
            ),
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.indeterminate,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.pressedOff,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.pressedOn,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.off
            ),
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.pressedIndeterminate,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressedDisabled.disabled,
                expectedOutput: GenericState_OffOnIndeterminatePressedDisabled.disabled
            )
        ]
    )
    func goesToNextState(
        input: GenericState_OffOnIndeterminatePressedDisabled,
        expectedOutput: GenericState_OffOnIndeterminatePressedDisabled
    ) {
        var output: GenericState_OffOnIndeterminatePressedDisabled = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
