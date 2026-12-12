//
//  GenericStateAndModelOffOnPressedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnPressedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isOn: false,
                isPressed: false,
                expectedOutput: GenericState_OffOnPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isOn: false,
                isPressed: true,
                expectedOutput: GenericState_OffOnPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isOn: true,
                isPressed: false,
                expectedOutput: GenericState_OffOnPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isOn: true,
                isPressed: true,
                expectedOutput: GenericState_OffOnPressedDisabled.disabled
            ),
            (
                isEnabled: true,
                isOn: false,
                isPressed: false,
                expectedOutput: GenericState_OffOnPressedDisabled.off
            ),
            (
                isEnabled: true,
                isOn: false,
                isPressed: true,
                expectedOutput: GenericState_OffOnPressedDisabled.pressedOff
            ),
            (
                isEnabled: true,
                isOn: true,
                isPressed: false,
                expectedOutput: GenericState_OffOnPressedDisabled.on
            ),
            (
                isEnabled: true,
                isOn: true,
                isPressed: true,
                expectedOutput: GenericState_OffOnPressedDisabled.pressedOn
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isOn: Bool,
        isPressed: Bool,
        expectedOutput: GenericState_OffOnPressedDisabled
    ) {
        let output: GenericState_OffOnPressedDisabled = .init(
            isEnabled: isEnabled,
            isOn: isOn,
            isPressed: isPressed
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: GenericState_OffOnPressedDisabled.off,
                expectedOutput: GenericState_OffOnPressedDisabled.on
            ),
            (
                input: GenericState_OffOnPressedDisabled.on,
                expectedOutput: GenericState_OffOnPressedDisabled.off
            ),
            (
                input: GenericState_OffOnPressedDisabled.pressedOff,
                expectedOutput: GenericState_OffOnPressedDisabled.on
            ),
            (
                input: GenericState_OffOnPressedDisabled.pressedOn,
                expectedOutput: GenericState_OffOnPressedDisabled.off
            ),
            (
                input: GenericState_OffOnPressedDisabled.disabled,
                expectedOutput: GenericState_OffOnPressedDisabled.disabled
            )
        ]
    )
    func goesToNextState(
        input: GenericState_OffOnPressedDisabled,
        expectedOutput: GenericState_OffOnPressedDisabled
    ) {
        var output: GenericState_OffOnPressedDisabled = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
