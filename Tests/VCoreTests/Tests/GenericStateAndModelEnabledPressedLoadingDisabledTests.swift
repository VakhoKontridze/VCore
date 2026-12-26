//
//  GenericStateAndModelEnabledPressedLoadingDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledPressedLoadingDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isPressed: false,
                isLoading: false,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: false,
                isLoading: true,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: true,
                isLoading: false,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.disabled
            ),
            (
                isEnabled: false,
                isPressed: true,
                isLoading: true,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.disabled
            ),
            (
                isEnabled: true,
                isPressed: false,
                isLoading: false,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.enabled
            ),
            (
                isEnabled: true,
                isPressed: false,
                isLoading: true,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.loading
            ),
            (
                isEnabled: true,
                isPressed: true,
                isLoading: false,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.pressed
            ),
            (
                isEnabled: true,
                isPressed: true,
                isLoading: true,
                expectedOutput: GenericState_EnabledPressedLoadingDisabled.loading
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isPressed: Bool,
        isLoading: Bool,
        expectedOutput: GenericState_EnabledPressedLoadingDisabled
    ) {
        let output: GenericState_EnabledPressedLoadingDisabled = .init(
            isEnabled: isEnabled,
            isPressed: isPressed,
            isLoading: isLoading
        )

        #expect(output == expectedOutput)
    }
}
