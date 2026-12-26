//
//  DefaultImageMemoryCacheTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct DefaultImageMemoryCacheTests {
    // MARK: Tests - Set and Get
    @Test
    func returnsStoredResizedImageForItsSizeOnly() throws {
        let cache: DefaultImageMemoryCache = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)

        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 32)) === image)
        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 64)) == nil)
    }

    // MARK: Tests - Delete
    @Test
    func deletesOnlyGivenSizeOfResizedImage() throws {
        let cache: DefaultImageMemoryCache = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 64), image: image)

        cache.delete(key: Self.resizedKey(Self.firstParameter, dimension: 32), deleteAllSizes: false)

        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 32)) == nil)
        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 64)) != nil)
    }

    @Test
    func deletesEverySizeOfResizedImageOfParameter() throws {
        let cache: DefaultImageMemoryCache = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 64), image: image)
        cache.set(key: Self.resizedKey(Self.secondParameter, dimension: 32), image: image)

        cache.delete(key: Self.resizedKey(Self.firstParameter, dimension: 32), deleteAllSizes: true)

        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 32)) == nil)
        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 64)) == nil)
        #expect(cache.get(key: Self.resizedKey(Self.secondParameter, dimension: 32)) != nil)
    }

    @Test(
        arguments: [
            (
                type: ImageMemoryCacheCacheType.original,
                expectedKeepsOriginal: false,
                expectedKeepsResized: true
            ),
            (
                type: ImageMemoryCacheCacheType.resized,
                expectedKeepsOriginal: true,
                expectedKeepsResized: false
            ),
            (
                type: ImageMemoryCacheCacheType.all,
                expectedKeepsOriginal: false,
                expectedKeepsResized: false
            )
        ]
    )
    func deletesAllImagesOfGivenType(
        type: ImageMemoryCacheCacheType,
        expectedKeepsOriginal: Bool,
        expectedKeepsResized: Bool
    ) throws {
        let cache: DefaultImageMemoryCache = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.originalKey(Self.firstParameter), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)

        cache.deleteAll(type: type)

        let originalImage: PlatformImage? = cache.get(key: Self.originalKey(Self.firstParameter))
        let resizedKey: ImageMemoryCacheResizedKey = Self.resizedKey(Self.firstParameter, dimension: 32)
        let resizedImage: PlatformImage? = cache.get(key: resizedKey)

        #expect((originalImage != nil) == expectedKeepsOriginal)
        #expect((resizedImage != nil) == expectedKeepsResized)
    }

    // MARK: Tests - Copy
    @Test
    func copiesOriginalAndEverySizeToDestination() throws {
        let cache: DefaultImageMemoryCache = .init()

        let original: PlatformImage = try ImageFixtures.image(dimension: 10)
        let smallResized: PlatformImage = try ImageFixtures.image(dimension: 10)
        let largeResized: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.originalKey(Self.firstParameter), image: original)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: smallResized)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 64), image: largeResized)
        cache.set(key: Self.resizedKey(Self.secondParameter, dimension: 32), image: original)

        cache.copy(sourceParameter: Self.firstParameter, destinationParameter: Self.thirdParameter)

        #expect(cache.get(key: Self.originalKey(Self.thirdParameter)) === original)
        #expect(cache.get(key: Self.resizedKey(Self.thirdParameter, dimension: 32)) === smallResized)
        #expect(cache.get(key: Self.resizedKey(Self.thirdParameter, dimension: 64)) === largeResized)
    }

    @Test
    func copyKeepsSourceImages() throws {
        let cache: DefaultImageMemoryCache = .init()

        let original: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.originalKey(Self.firstParameter), image: original)

        cache.copy(sourceParameter: Self.firstParameter, destinationParameter: Self.thirdParameter)

        #expect(cache.get(key: Self.originalKey(Self.firstParameter)) === original)
    }

    @Test
    func copyDoesNotTouchUnrelatedParameter() throws {
        let cache: DefaultImageMemoryCache = .init()
        let image: PlatformImage = try ImageFixtures.image(dimension: 10)

        cache.set(key: Self.resizedKey(Self.secondParameter, dimension: 32), image: image)

        cache.copy(sourceParameter: Self.firstParameter, destinationParameter: Self.thirdParameter)

        #expect(cache.get(key: Self.resizedKey(Self.thirdParameter, dimension: 32)) == nil)
    }

    // MARK: Fixtures
    private static let firstParameter: ImageRepositoryParameter = .asset(name: "first")
    private static let secondParameter: ImageRepositoryParameter = .asset(name: "second")
    private static let thirdParameter: ImageRepositoryParameter = .asset(name: "third")

    private static func originalKey(
        _ parameter: ImageRepositoryParameter
    ) -> ImageMemoryCacheOriginalKey {
        .init(parameter: parameter)
    }

    private static func resizedKey(
        _ parameter: ImageRepositoryParameter,
        dimension: CGFloat
    ) -> ImageMemoryCacheResizedKey {
        .init(parameter: parameter, size: CGSize(dimension: dimension))
    }
}
