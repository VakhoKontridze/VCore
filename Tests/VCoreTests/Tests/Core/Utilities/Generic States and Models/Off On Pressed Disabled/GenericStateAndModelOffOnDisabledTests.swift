//
//  GenericStateAndModelOffOnDisabledTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
import VCore

nonisolated struct GenericStateAndModelOffOnDisabledTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                isEnabled: false,
                isOn: false,
                expectedOutput: GenericState_OffOnDisabled.disabled
            ),
            (
                isEnabled: false,
                isOn: true,
                expectedOutput: GenericState_OffOnDisabled.disabled
            ),
            (
                isEnabled: true,
                isOn: false,
                expectedOutput: GenericState_OffOnDisabled.off
            ),
            (
                isEnabled: true,
                isOn: true,
                expectedOutput: GenericState_OffOnDisabled.on
            )
        ]
    )
    func mapsFlagsToState(
        isEnabled: Bool,
        isOn: Bool,
        expectedOutput: GenericState_OffOnDisabled
    ) {
        let output: GenericState_OffOnDisabled = .init(
            isEnabled: isEnabled,
            isOn: isOn
        )

        #expect(output == expectedOutput)
    }
}
