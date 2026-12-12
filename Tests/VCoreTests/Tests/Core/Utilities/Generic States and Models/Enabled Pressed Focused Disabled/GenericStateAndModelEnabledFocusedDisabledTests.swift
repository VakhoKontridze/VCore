//
//  GenericStateAndModelEnabledFocusedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledFocusedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isFocused: false,
                expectedOutput: GenericState_EnabledFocusedDisabled.disabled
            ),
            (
                isEnabled: false,
                isFocused: true,
                expectedOutput: GenericState_EnabledFocusedDisabled.disabled
            ),
            (
                isEnabled: true,
                isFocused: false,
                expectedOutput: GenericState_EnabledFocusedDisabled.enabled
            ),
            (
                isEnabled: true,
                isFocused: true,
                expectedOutput: GenericState_EnabledFocusedDisabled.focused
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isFocused: Bool,
        expectedOutput: GenericState_EnabledFocusedDisabled
    ) {
        let output: GenericState_EnabledFocusedDisabled = .init(
            isEnabled: isEnabled,
            isFocused: isFocused
        )

        #expect(output == expectedOutput)
    }
}
