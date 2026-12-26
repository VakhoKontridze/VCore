//
//  GenericStateAndModelOffOnIndeterminateTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnIndeterminateTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: GenericState_OffOnIndeterminate.off,
                expectedOutput: GenericState_OffOnIndeterminate.on
            ),
            (
                input: GenericState_OffOnIndeterminate.on,
                expectedOutput: GenericState_OffOnIndeterminate.off
            ),
            (
                input: GenericState_OffOnIndeterminate.indeterminate,
                expectedOutput: GenericState_OffOnIndeterminate.on
            )
        ]
    )
    func goesToNextState(
        input: GenericState_OffOnIndeterminate,
        expectedOutput: GenericState_OffOnIndeterminate
    ) {
        var output: GenericState_OffOnIndeterminate = input
        output.setNextState()

        #expect(output == expectedOutput)
    }
}
