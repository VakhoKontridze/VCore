//
//  DefaultImageProgressMemoryCacheTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct DefaultImageProgressMemoryCacheTests {
    // MARK: Tests - Cancel
    @Test
    func cancelsOnlyGivenSizeOfResizedImage() async throws {
        let cache: DefaultImageProgressMemoryCache = .init()
        let operation: HeldOperation = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        let smallTask: Task<Int, any Error> = Self.runResized(
            cache: cache,
            operation: operation,
            image: image,
            parameter: Self.firstParameter,
            dimension: 32
        )

        let largeTask: Task<Int, any Error> = Self.runResized(
            cache: cache,
            operation: operation,
            image: image,
            parameter: Self.firstParameter,
            dimension: 64
        )

        try await operation.waitForCall(count: 2)

        cache.cancel(key: Self.resizedKey(Self.firstParameter, dimension: 32), cancelAllSizes: false)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await smallTask.value }
        #expect(try await largeTask.value == 64)
    }

    @Test
    func cancelsEverySizeOfResizedImageOfParameter() async throws {
        let cache: DefaultImageProgressMemoryCache = .init()
        let operation: HeldOperation = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        let smallTask: Task<Int, any Error> = Self.runResized(
            cache: cache,
            operation: operation,
            image: image,
            parameter: Self.firstParameter,
            dimension: 32
        )

        let largeTask: Task<Int, any Error> = Self.runResized(
            cache: cache,
            operation: operation,
            image: image,
            parameter: Self.firstParameter,
            dimension: 64
        )

        let otherTask: Task<Int, any Error> = Self.runResized(
            cache: cache,
            operation: operation,
            image: image,
            parameter: Self.secondParameter,
            dimension: 32
        )

        try await operation.waitForCall(count: 3)

        cache.cancel(key: Self.resizedKey(Self.firstParameter, dimension: 32), cancelAllSizes: true)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await smallTask.value }
        await #expect(throws: CancellationError.self) { try await largeTask.value }
        #expect(try await otherTask.value == 32)
    }

    @Test
    func cancelsAllOperationsOfGivenTypeOnly() async throws {
        let cache: DefaultImageProgressMemoryCache = .init()
        let operation: HeldOperation = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        let originalTask: Task<PlatformImage, any Error> = .init {
            try await cache.run(
                key: Self.originalKey(Self.firstParameter),
                operation: {
                    _ = try await operation.run(0)

                    return image
                }
            )
        }

        let resizedTask: Task<Int, any Error> = Self.runResized(
            cache: cache,
            operation: operation,
            image: image,
            parameter: Self.firstParameter,
            dimension: 32
        )

        try await operation.waitForCall(count: 2)

        cache.cancelAll(type: .original)
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await originalTask.value }
        #expect(try await resizedTask.value == 32)
    }

    // MARK: Helpers
    private static func runResized(
        cache: DefaultImageProgressMemoryCache,
        operation: HeldOperation,
        image: PlatformImage,
        parameter: ImageRepositoryParameter,
        dimension: CGFloat
    ) -> Task<Int, any Error> {
        .init {
            _ = try await cache.run(
                key: resizedKey(parameter, dimension: dimension),
                operation: {
                    _ = try await operation.run(0)

                    return image
                }
            )

            return Int(dimension)
        }
    }

    // MARK: Fixtures
    private static let firstParameter: ImageRepositoryParameter = .asset(name: "first")
    private static let secondParameter: ImageRepositoryParameter = .asset(name: "second")

    private static func originalKey(
        _ parameter: ImageRepositoryParameter
    ) -> ImageProgressMemoryCacheOriginalKey {
        .init(parameter: parameter)
    }

    private static func resizedKey(
        _ parameter: ImageRepositoryParameter,
        dimension: CGFloat
    ) -> ImageProgressMemoryCacheResizedKey {
        .init(parameter: parameter, size: CGSize(dimension: dimension))
    }
}
