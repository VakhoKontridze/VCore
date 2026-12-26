//
//  GenericStateAndModelEnabledPressedFocusedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledPressedFocusedTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isPressed: false,
                isFocused: false,
                expectedOutput: GenericState_EnabledPressedFocused.enabled
            ),
            (
                isPressed: false,
                isFocused: true,
                expectedOutput: GenericState_EnabledPressedFocused.focused
            ),
            (
                isPressed: true,
                isFocused: false,
                expectedOutput: GenericState_EnabledPressedFocused.pressed
            ),
            (
                isPressed: true,
                isFocused: true,
                expectedOutput: GenericState_EnabledPressedFocused.focused
            )
        ]
    )
    func mapsFlagsToState(
        isPressed: Bool,
        isFocused: Bool,
        expectedOutput: GenericState_EnabledPressedFocused
    ) {
        let output: GenericState_EnabledPressedFocused = .init(
            isPressed: isPressed,
            isFocused: isFocused
        )

        #expect(output == expectedOutput)
    }
}
