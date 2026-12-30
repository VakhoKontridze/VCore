//
//  DefaultImageDiskCacheTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct DefaultImageDiskCacheTests {
    // MARK: Tests - Set and Get
    @Test
    func roundTripsOriginalImage() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        #expect(cache.get(key: Self.originalKey(Self.firstParameter)) == nil)

        cache.set(key: Self.originalKey(Self.firstParameter), image: image)

        #expect(cache.get(key: Self.originalKey(Self.firstParameter)) != nil)
        #expect(cache.get(key: Self.originalKey(Self.secondParameter)) == nil)
    }

    @Test
    func roundTripsResizedImageForItsSizeOnly() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)

        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 32)) != nil)
        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 64)) == nil)
    }

    @Test
    func ignoresParameterWithoutDiskIdentifier() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        let parameter: ImageRepositoryParameter = .image(image: image)

        cache.set(key: Self.originalKey(parameter), image: image)

        #expect(cache.get(key: Self.originalKey(parameter)) == nil)
        #expect(try Self.fileNames(in: directory.url).isEmpty)
    }

    // MARK: Tests - Delete
    @Test
    func deletesOnlyGivenOriginalImage() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        cache.set(key: Self.originalKey(Self.firstParameter), image: image)
        cache.set(key: Self.originalKey(Self.secondParameter), image: image)

        cache.delete(key: Self.originalKey(Self.firstParameter))

        #expect(cache.get(key: Self.originalKey(Self.firstParameter)) == nil)
        #expect(cache.get(key: Self.originalKey(Self.secondParameter)) != nil)
    }

    @Test
    func deletesOnlyGivenSizeOfResizedImage() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 64), image: image)

        cache.delete(
            key: Self.resizedKey(Self.firstParameter, dimension: 32),
            deleteAllSizes: false
        )

        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 32)) == nil)
        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 64)) != nil)
    }

    @Test
    func deletesEverySizeOfResizedImageOfParameter() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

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
                type: ImageDiskCacheCacheType.original,
                expectedKeepsOriginal: false,
                expectedKeepsResized: true
            ),
            (
                type: ImageDiskCacheCacheType.resized,
                expectedKeepsOriginal: true,
                expectedKeepsResized: false
            ),
            (
                type: ImageDiskCacheCacheType.all,
                expectedKeepsOriginal: false,
                expectedKeepsResized: false
            )
        ]
    )
    func deletesAllImagesOfGivenType(
        type: ImageDiskCacheCacheType,
        expectedKeepsOriginal: Bool,
        expectedKeepsResized: Bool
    ) throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        cache.set(key: Self.originalKey(Self.firstParameter), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)

        cache.deleteAll(type: type)

        let originalImage: PlatformImage? = cache.get(key: Self.originalKey(Self.firstParameter))
        let resizedKey: ImageDiskCacheResizedKey = Self.resizedKey(Self.firstParameter, dimension: 32)
        let resizedImage: PlatformImage? = cache.get(key: resizedKey)

        #expect((originalImage != nil) == expectedKeepsOriginal)
        #expect((resizedImage != nil) == expectedKeepsResized)
    }

    // MARK: Tests - Copy
    @Test
    func copiesOriginalAndEverySizeToDestination() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        cache.set(key: Self.originalKey(Self.firstParameter), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)
        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 64), image: image)
        cache.set(key: Self.resizedKey(Self.secondParameter, dimension: 32), image: image)

        cache.copy(sourceParameter: Self.firstParameter, destinationParameter: Self.thirdParameter)

        #expect(cache.get(key: Self.originalKey(Self.thirdParameter)) != nil)
        #expect(cache.get(key: Self.resizedKey(Self.thirdParameter, dimension: 32)) != nil)
        #expect(cache.get(key: Self.resizedKey(Self.thirdParameter, dimension: 64)) != nil)

        #expect(cache.get(key: Self.originalKey(Self.firstParameter)) != nil)
        #expect(cache.get(key: Self.resizedKey(Self.firstParameter, dimension: 32)) != nil)
    }

    @Test
    func copyKeepsSizeSuffixOfResizedImage() throws {
        let directory: TemporaryDirectory = try .init()
        let cache: DefaultImageDiskCache = .init(rootURL: directory.url)
        let image: PlatformImage = try ImageFixtures.image(dimension: 32)

        cache.set(key: Self.resizedKey(Self.firstParameter, dimension: 32), image: image)

        let resizedDirectoryURL: URL = directory.url.appending(path: "resized")

        let sourceFileNames: [String] = try Self.fileNames(in: resizedDirectoryURL)

        cache.copy(sourceParameter: Self.firstParameter, destinationParameter: Self.thirdParameter)

        let fileNames: [String] = try Self.fileNames(in: resizedDirectoryURL)

        #expect(sourceFileNames.count == 1)
        #expect(fileNames.count == 2)
        #expect(fileNames.allSatisfy { $0.hasSuffix("_32x32.jpg") })
    }

    // MARK: Tests - Evict
    @Test
    func evictsFilesPastMaxAge() throws {
        let directory: TemporaryDirectory = try .init()

        let cache: DefaultImageDiskCache = .init(
            rootURL: directory.url,
            configuration: Self.configuration(maxAge: 3_600)
        )

        let originalDirectoryURL: URL = try Self.makeDirectory(named: "original", in: directory.url)
        try Self.makeDirectory(named: "resized", in: directory.url)

        try Self.writeFile(named: "old.jpg", in: originalDirectoryURL, secondsSince1970: 0)

        try Self.writeFile(
            named: "new.jpg",
            in: originalDirectoryURL,
            secondsSince1970: Self.farFutureSeconds
        )

        cache.evictIfNeeded()

        #expect(try Self.fileNames(in: originalDirectoryURL) == ["new.jpg"])
    }

    @Test
    func evictsLeastRecentlyUsedFilesPastByteLimit() throws {
        let directory: TemporaryDirectory = try .init()

        let cache: DefaultImageDiskCache = .init(
            rootURL: directory.url,
            configuration: Self.configuration(originalMaxBytes: 25)
        )

        let originalDirectoryURL: URL = try Self.makeDirectory(named: "original", in: directory.url)
        try Self.makeDirectory(named: "resized", in: directory.url)

        try Self.writeFile(named: "d.jpg", in: originalDirectoryURL, secondsSince1970: 4)
        try Self.writeFile(named: "a.jpg", in: originalDirectoryURL, secondsSince1970: 1)
        try Self.writeFile(named: "c.jpg", in: originalDirectoryURL, secondsSince1970: 3)
        try Self.writeFile(named: "b.jpg", in: originalDirectoryURL, secondsSince1970: 2)

        cache.evictIfNeeded()

        #expect(try Self.fileNames(in: originalDirectoryURL) == ["c.jpg", "d.jpg"])
    }

    @Test
    func evictsOriginalAndResizedImagesByTheirOwnByteLimits() throws {
        let directory: TemporaryDirectory = try .init()

        let cache: DefaultImageDiskCache = .init(
            rootURL: directory.url,
            configuration: Self.configuration(originalMaxBytes: 1_000, resizedMaxBytes: 15)
        )

        let originalDirectoryURL: URL = try Self.makeDirectory(named: "original", in: directory.url)
        let resizedDirectoryURL: URL = try Self.makeDirectory(named: "resized", in: directory.url)

        try Self.writeFile(named: "a.jpg", in: originalDirectoryURL, secondsSince1970: 1)
        try Self.writeFile(named: "b.jpg", in: originalDirectoryURL, secondsSince1970: 2)

        try Self.writeFile(named: "a.jpg", in: resizedDirectoryURL, secondsSince1970: 1)
        try Self.writeFile(named: "b.jpg", in: resizedDirectoryURL, secondsSince1970: 2)

        cache.evictIfNeeded()

        #expect(try Self.fileNames(in: originalDirectoryURL) == ["a.jpg", "b.jpg"])
        #expect(try Self.fileNames(in: resizedDirectoryURL) == ["b.jpg"])
    }

    // MARK: Helpers
    private static func fileNames(in directoryURL: URL) throws -> [String] {
        guard FileManager.default.fileExists(atPath: directoryURL.path()) else { return [] }

        return try FileManager.default.contentsOfDirectory(atPath: directoryURL.path()).sorted()
    }

    @discardableResult
    private static func makeDirectory(named name: String, in directoryURL: URL) throws -> URL {
        let url: URL = directoryURL.appending(path: name, directoryHint: .isDirectory)

        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)

        return url
    }

    private static func writeFile(
        named name: String,
        in directoryURL: URL,
        secondsSince1970: TimeInterval
    ) throws {
        let url: URL = directoryURL.appending(path: name, directoryHint: .notDirectory)

        try Data(count: Self.fileByteCount).write(to: url)

        try FileManager.default.setAttributes(
            [.modificationDate: Date(timeIntervalSince1970: secondsSince1970)],
            ofItemAtPath: url.path()
        )
    }

    // MARK: Fixtures
    private static let firstParameter: ImageRepositoryParameter = .asset(name: "first")
    private static let secondParameter: ImageRepositoryParameter = .asset(name: "second")
    private static let thirdParameter: ImageRepositoryParameter = .asset(name: "third")

    private static let fileByteCount: Int = 10
    private static let farFutureSeconds: TimeInterval = 7_000_000_000 // Within what a file system stores

    private static func originalKey(
        _ parameter: ImageRepositoryParameter
    ) -> ImageDiskCacheOriginalKey {
        .init(parameter: parameter)
    }

    private static func resizedKey(
        _ parameter: ImageRepositoryParameter,
        dimension: CGFloat
    ) -> ImageDiskCacheResizedKey {
        .init(parameter: parameter, size: CGSize(dimension: dimension))
    }

    // Defaults to limits and an age that no fixture file reaches
    private static func configuration(
        originalMaxBytes: Int = 1_000_000,
        resizedMaxBytes: Int = 1_000_000,
        maxAge: TimeInterval = 10_000_000_000
    ) -> DefaultImageDiskCache.Configuration {
        .init(
            originalCompressionQuality: 0.9,
            resizedCompressionQuality: 0.7,
            originalMaxBytes: originalMaxBytes,
            resizedMaxBytes: resizedMaxBytes,
            maxAge: maxAge
        )
    }

    // MARK: Types
    // Empty directory that is removed once the owner is gone
    nonisolated private final class TemporaryDirectory: Sendable {
        // MARK: Properties
        let url: URL

        // MARK: Initializers
        init() throws {
            self.url = FileManager.default
                .temporaryDirectory
                .appending(path: "VCoreTests-\(UUID().uuidString)", directoryHint: .isDirectory)

            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }

        deinit {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
