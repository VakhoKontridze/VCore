//
//  GenericStateAndModelOffOnIndeterminateDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnIndeterminateDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.off,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.on,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.disabled
            ),
            (
                isEnabled: false,
                state: GenericState_OffOnIndeterminate.indeterminate,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.disabled
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.off,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.off
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.on,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.on
            ),
            (
                isEnabled: true,
                state: GenericState_OffOnIndeterminate.indeterminate,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.indeterminate
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        state: GenericState_OffOnIndeterminate,
        expectedOutput: GenericState_OffOnIndeterminateDisabled
    ) {
        let output: GenericState_OffOnIndeterminateDisabled = .init(
            isEnabled: isEnabled,
            state: state
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                input: GenericState_OffOnIndeterminateDisabled.off,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.on
            ),
            (
                input: GenericState_OffOnIndeterminateDisabled.on,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.off
            ),
            (
                input: GenericState_OffOnIndeterminateDisabled.indeterminate,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.on
            ),
            (
                input: GenericState_OffOnIndeterminateDisabled.disabled,
                expectedOutput: GenericState_OffOnIndeterminateDisabled.disabled
            )
        ]
    )
    func goesToNextState(
        input: GenericState_OffOnIndeterminateDisabled,
        expectedOutput: GenericState_OffOnIndeterminateDisabled
    ) {
        var output: GenericState_OffOnIndeterminateDisabled = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
