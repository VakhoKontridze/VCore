//
//  GenericStateAndModelEnabledLoadingDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelEnabledLoadingDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isLoading: false,
                expectedOutput: GenericState_EnabledLoadingDisabled.disabled
            ),
            (
                isEnabled: false,
                isLoading: true,
                expectedOutput: GenericState_EnabledLoadingDisabled.disabled
            ),
            (
                isEnabled: true,
                isLoading: false,
                expectedOutput: GenericState_EnabledLoadingDisabled.enabled
            ),
            (
                isEnabled: true,
                isLoading: true,
                expectedOutput: GenericState_EnabledLoadingDisabled.loading
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isLoading: Bool,
        expectedOutput: GenericState_EnabledLoadingDisabled
    ) {
        let output: GenericState_EnabledLoadingDisabled = .init(
            isEnabled: isEnabled,
            isLoading: isLoading
        )

        #expect(output == expectedOutput)
    }
}
