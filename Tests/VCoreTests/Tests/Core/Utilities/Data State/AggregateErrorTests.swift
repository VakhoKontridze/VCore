//
//  AggregateErrorTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct AggregateErrorTests {
    // MARK: Tests - Description
    @Test(
        arguments: [
            (
                messages: [] as [String],
                expectedDescription: ""
            ),
            (
                messages: ["Failed to load"],
                expectedDescription: "Failed to load"
            ),
            (
                messages: ["Failed to load."],
                expectedDescription: "Failed to load."
            ),
            (
                messages: ["Failed to load", "Timed out"],
                expectedDescription: "Failed to load. Timed out."
            ),
            (
                messages: ["Failed to load.", "Timed out!", "Try again?"],
                expectedDescription: "Failed to load. Timed out! Try again?"
            ),
            (
                messages: ["  Failed to load  ", " Timed out\n"],
                expectedDescription: "Failed to load. Timed out."
            ),
            (
                messages: ["", "Failed to load", "  "],
                expectedDescription: "Failed to load"
            ),
            (
                messages: ["", "  "],
                expectedDescription: ""
            )
        ]
    )
    func joinsMessagesIntoParagraph(
        messages: [String],
        expectedDescription: String
    ) {
        let error: AggregateError = .init(messages.map { MessageError($0) })

        #expect(error.description == expectedDescription)
    }

    // MARK: Tests - Equality
    @Test
    func comparesByDescription() {
        let error: AggregateError = .init([MessageError("Failed to load"), MessageError("Timed out")])

        #expect(error == AggregateError([MessageError("Failed to load"), MessageError("Timed out")]))
        #expect(error != AggregateError([MessageError("Failed to load")]))
    }
}
