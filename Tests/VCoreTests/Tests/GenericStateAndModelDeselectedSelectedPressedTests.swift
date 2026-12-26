//
//  GenericStateAndModelDeselectedSelectedPressedTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelDeselectedSelectedPressedTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: GenericState_DeselectedSelectedPressed.deselected,
                expectedOutput: GenericState_DeselectedSelectedPressed.selected
            ),
            (
                input: GenericState_DeselectedSelectedPressed.selected,
                expectedOutput: GenericState_DeselectedSelectedPressed.deselected
            ),
            (
                input: GenericState_DeselectedSelectedPressed.pressedDeselected,
                expectedOutput: GenericState_DeselectedSelectedPressed.selected
            ),
            (
                input: GenericState_DeselectedSelectedPressed.pressedSelected,
                expectedOutput: GenericState_DeselectedSelectedPressed.deselected
            )
        ]
    )
    func goesToNextState(
        input: GenericState_DeselectedSelectedPressed,
        expectedOutput: GenericState_DeselectedSelectedPressed
    ) {
        var output: GenericState_DeselectedSelectedPressed = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
