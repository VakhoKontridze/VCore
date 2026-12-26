//
//  GenericStateAndModelOffOnIndeterminatePressedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnIndeterminatePressedTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: GenericState_OffOnIndeterminatePressed.off,
                expectedOutput: GenericState_OffOnIndeterminatePressed.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressed.on,
                expectedOutput: GenericState_OffOnIndeterminatePressed.off
            ),
            (
                input: GenericState_OffOnIndeterminatePressed.indeterminate,
                expectedOutput: GenericState_OffOnIndeterminatePressed.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressed.pressedOff,
                expectedOutput: GenericState_OffOnIndeterminatePressed.on
            ),
            (
                input: GenericState_OffOnIndeterminatePressed.pressedOn,
                expectedOutput: GenericState_OffOnIndeterminatePressed.off
            ),
            (
                input: GenericState_OffOnIndeterminatePressed.pressedIndeterminate,
                expectedOutput: GenericState_OffOnIndeterminatePressed.on
            )
        ]
    )
    func goesToNextState(
        input: GenericState_OffOnIndeterminatePressed,
        expectedOutput: GenericState_OffOnIndeterminatePressed
    ) {
        var output: GenericState_OffOnIndeterminatePressed = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
