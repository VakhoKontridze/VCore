//
//  ArrayBinaryAppendTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 20.05.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct ArrayBinaryAppendTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                input: [1, 2, 4, 5, 6],
                element: 3,
                expectedOutput: [1, 2, 3, 4, 5, 6],
                expectedIndex: 2
            ),
            (
                input: [2, 3, 4],
                element: 1,
                expectedOutput: [1, 2, 3, 4],
                expectedIndex: 0
            ),
            (
                input: [1, 2, 3],
                element: 4,
                expectedOutput: [1, 2, 3, 4],
                expectedIndex: 3
            ),
            (
                input: [],
                element: 1,
                expectedOutput: [1],
                expectedIndex: 0
            ),
            (
                input: [1],
                element: 2,
                expectedOutput: [1, 2],
                expectedIndex: 1
            )
        ]
    )
    func insertsElementInOrder(
        input: [Int],
        element: Int,
        expectedOutput: [Int],
        expectedIndex: Int
    ) {
        var output: [Int] = input
        let index: Int = output.binaryAppend(element) { $0 < $1 }

        #expect(output == expectedOutput)
        #expect(index == expectedIndex)
    }

    @Test
    func insertsElementInDescendingOrder() {
        var output: [Int] = [5, 4, 2, 1]
        let index: Int = output.binaryAppend(3) { $0 > $1 }

        #expect(output == [5, 4, 3, 2, 1])
        #expect(index == 2)
    }

    @Test
    func insertsElementByKeyPath() {
        var output: [Item] = [
            Item(value: 1, name: "a"),
            Item(value: 3, name: "b")
        ]

        let index: Int = output.binaryAppend(
            Item(value: 2, name: "c"),
            by: \.value
        )

        #expect(output.map { $0.name } == ["a", "c", "b"])
        #expect(index == 1)
    }

    // MARK: Types
    private struct Item {
        let value: Int
        let name: String
    }
}
