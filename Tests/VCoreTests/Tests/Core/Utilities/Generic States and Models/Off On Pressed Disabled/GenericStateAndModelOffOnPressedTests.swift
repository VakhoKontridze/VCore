//
//  GenericStateAndModelOffOnPressedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnPressedTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: GenericState_OffOnPressed.off,
                expectedOutput: GenericState_OffOnPressed.on
            ),
            (
                input: GenericState_OffOnPressed.on,
                expectedOutput: GenericState_OffOnPressed.off
            ),
            (
                input: GenericState_OffOnPressed.pressedOff,
                expectedOutput: GenericState_OffOnPressed.on
            ),
            (
                input: GenericState_OffOnPressed.pressedOn,
                expectedOutput: GenericState_OffOnPressed.off
            )
        ]
    )
    func goesToNextState(
        input: GenericState_OffOnPressed,
        expectedOutput: GenericState_OffOnPressed
    ) {
        var output: GenericState_OffOnPressed = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
