//
//  AsyncStreamingObservationContainerTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Foundation
import Testing
@testable import VCore

struct AsyncStreamingObservationContainerTests {
    // MARK: Tests
    @Test
    func streamsEachNewValueToEverySubscriber() async throws {
        let container: AsyncStreamingObservationContainer<Int> = .init(1)

        let firstStream: AsyncStream<Int> = container.asyncStream
        let secondStream: AsyncStream<Int> = container.asyncStream

        container.value = 2
        container.value = 3

        let firstOutput: [Int] = try await withTimeout(timeout: .seconds(10)) {
            await Self.values(of: firstStream, count: 2)
        }

        let secondOutput: [Int] = try await withTimeout(timeout: .seconds(10)) {
            await Self.values(of: secondStream, count: 2)
        }

        #expect(firstOutput == [2, 3])
        #expect(secondOutput == [2, 3])
    }

    @Test
    func finishesStreamsWhenReleased() async throws {
        var container: AsyncStreamingObservationContainer<Int>? = .init(1)

        let stream: AsyncStream<Int> = try #require(container).asyncStream

        container = nil

        let output: [Int] = try await withTimeout(timeout: .seconds(10)) {
            await Self.values(of: stream, count: 1)
        }

        #expect(output.isEmpty)
    }

    // MARK: Helpers
    private static func values(of stream: AsyncStream<Int>, count: Int) async -> [Int] {
        var output: [Int] = []

        for await value in stream {
            output.append(value)

            if output.count == count { break }
        }

        return output
    }
}
