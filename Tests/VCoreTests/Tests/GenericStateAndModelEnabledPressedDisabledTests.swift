//
//  GenericStateAndModelEnabledPressedDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledPressedDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isPressed: false,
                expectedOutput: GenericState_EnabledPressedDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: true,
                expectedOutput: GenericState_EnabledPressedDisabled.disabled
            ),
            (
                isEnabled: true,
                isPressed: false,
                expectedOutput: GenericState_EnabledPressedDisabled.enabled
            ),
            (
                isEnabled: true,
                isPressed: true,
                expectedOutput: GenericState_EnabledPressedDisabled.pressed
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isPressed: Bool,
        expectedOutput: GenericState_EnabledPressedDisabled
    ) {
        let output: GenericState_EnabledPressedDisabled = .init(
            isEnabled: isEnabled,
            isPressed: isPressed
        )

        #expect(output == expectedOutput)
    }
}
