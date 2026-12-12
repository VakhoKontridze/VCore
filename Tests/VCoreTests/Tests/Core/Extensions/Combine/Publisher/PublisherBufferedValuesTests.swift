//
//  PublisherBufferedValuesTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 02.12.26.
//

import Combine
import Testing
@testable import VCore

nonisolated struct PublisherBufferedValuesTests {
    // MARK: Tests
    @Test
    func deliversValuesSentBackToBack() async {
        let subject: PassthroughSubject<Int, Never> = .init()
        var iterator: AsyncPublisher<Publishers.Buffer<PassthroughSubject<Int, Never>>>.Iterator =
            subject.bufferedValues.makeAsyncIterator()

        subject.send(1)
        subject.send(2)
        subject.send(3)
        subject.send(completion: .finished)

        var values: [Int] = []
        while let value: Int = await iterator.next() {
            values.append(value)
        }

        #expect(values == [1, 2, 3])
    }

    @Test
    func deliversThrowingValuesSentBackToBack() async throws {
        let subject: PassthroughSubject<Int, any Error> = .init()
        var iterator: AsyncThrowingPublisher<Publishers.Buffer<PassthroughSubject<Int, any Error>>>.Iterator =
            subject.bufferedValues.makeAsyncIterator()

        subject.send(1)
        subject.send(2)
        subject.send(completion: .finished)

        var values: [Int] = []
        while let value: Int = try await iterator.next() {
            values.append(value)
        }

        #expect(values == [1, 2])
    }
}
