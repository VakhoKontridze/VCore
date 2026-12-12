//
//  GenericStateAndModelEnabledPressedLoadingTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledPressedLoadingTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isPressed: false,
                isLoading: false,
                expectedOutput: GenericState_EnabledPressedLoading.enabled
            ),
            (
                isPressed: false,
                isLoading: true,
                expectedOutput: GenericState_EnabledPressedLoading.loading
            ),
            (
                isPressed: true,
                isLoading: false,
                expectedOutput: GenericState_EnabledPressedLoading.pressed
            ),
            (
                isPressed: true,
                isLoading: true,
                expectedOutput: GenericState_EnabledPressedLoading.loading
            )
        ]
    )
    func mapsFlagsToState(
        isPressed: Bool,
        isLoading: Bool,
        expectedOutput: GenericState_EnabledPressedLoading
    ) {
        let output: GenericState_EnabledPressedLoading = .init(
            isPressed: isPressed,
            isLoading: isLoading
        )

        #expect(output == expectedOutput)
    }
}
