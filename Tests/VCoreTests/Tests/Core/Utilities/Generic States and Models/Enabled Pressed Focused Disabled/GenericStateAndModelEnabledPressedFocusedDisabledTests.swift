//
//  GenericStateAndModelEnabledPressedFocusedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledPressedFocusedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isPressed: false,
                isFocused: false,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: false,
                isFocused: true,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: true,
                isFocused: false,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: true,
                isFocused: true,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.disabled
            ),
            (
                isEnabled: true,
                isPressed: false,
                isFocused: false,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.enabled
            ),
            (
                isEnabled: true,
                isPressed: false,
                isFocused: true,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.focused
            ),
            (
                isEnabled: true,
                isPressed: true,
                isFocused: false,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.pressed
            ),
            (
                isEnabled: true,
                isPressed: true,
                isFocused: true,
                expectedOutput: GenericState_EnabledPressedFocusedDisabled.focused
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isPressed: Bool,
        isFocused: Bool,
        expectedOutput: GenericState_EnabledPressedFocusedDisabled
    ) {
        let output: GenericState_EnabledPressedFocusedDisabled = .init(
            isEnabled: isEnabled,
            isPressed: isPressed,
            isFocused: isFocused
        )

        #expect(output == expectedOutput)
    }
}
