//
//  DefaultImageRepositoryTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 21/10/26.
//

// Runs on `MainActor` to simulate real-life scenario, where `ImageStore` calls the repository from a view

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
import os
import Testing
@testable import VCore

struct DefaultImageRepositoryTests {
    // MARK: Tests - Threading
    @Test
    func fetchRunsOffMainThread() async throws {
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 10)
        let imageDiskCache: RecordingDiskCache = .init()

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageDiskCache: imageDiskCache
        )

        _ = try await repository.fetchOriginalImage(
            parameter: .data(data: try Self.imageData()),
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        #expect(imageDiskCache.didReadOnMainThread == false)
        #expect(imageFetchWorker.didFetchOnMainThread == false)

        // Disk write is detached, so it's awaited separately
        try await imageDiskCache.waitForWrites(count: 1)

        #expect(imageDiskCache.didWriteOnMainThread == false)
    }

    // MARK: Tests - Cache Reads
    @Test
    func returnsMemoryHitWithoutFetching() async throws {
        let cachedImage: PlatformImage = try ImageFixtures.image(dimension: 11)
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 22)
        let imageMemoryCache: DefaultImageMemoryCache = .init()

        imageMemoryCache.set(key: Self.memoryOriginalKey, image: cachedImage)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageMemoryCache: imageMemoryCache
        )

        let output: PlatformImage = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        #expect(output === cachedImage)
        #expect(imageFetchWorker.fetchCount == 0)
    }

    @Test
    func readsDiskOnMemoryMissAndPromotesHitToMemory() async throws {
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 22)
        let imageDiskCache: RecordingDiskCache = try Self.makeDiskCache(originalDimension: 11)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageDiskCache: imageDiskCache
        )

        let output: PlatformImage = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        #expect(output.size == CGSize(dimension: 11))
        #expect(Self.originalSizeInMemory(of: repository) == CGSize(dimension: 11))
        #expect(imageFetchWorker.fetchCount == 0)
    }

    @Test
    func ignoresDiskHitWhenStorageIsMemoryOnly() async throws {
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 22)
        let imageDiskCache: RecordingDiskCache = try Self.makeDiskCache(originalDimension: 11)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageDiskCache: imageDiskCache
        )

        let output: PlatformImage = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .useCache,
            cacheStorage: .memory,
            progressCacheStorage: .memory
        )

        #expect(output.size == CGSize(dimension: 22))
        #expect(imageFetchWorker.fetchCount == 1)
    }

    @Test
    func reloadIgnoringCacheFetchesDespiteBothCaches() async throws {
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 22)
        let imageMemoryCache: DefaultImageMemoryCache = try Self.makeMemoryCache(originalDimension: 11)
        let imageDiskCache: RecordingDiskCache = try Self.makeDiskCache(originalDimension: 11)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageMemoryCache: imageMemoryCache,
            imageDiskCache: imageDiskCache
        )

        let output: PlatformImage = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .reloadIgnoringCache,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        #expect(output.size == CGSize(dimension: 22))
        #expect(imageFetchWorker.fetchCount == 1)
        #expect(Self.originalSizeInMemory(of: repository) == CGSize(dimension: 22))
    }

    @Test
    func returnCacheDataDontLoadThrowsOnMissWithoutFetching() async throws {
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 22)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker
        )

        await #expect(throws: ImageRepositoryError.imageNotInCache) {
            try await repository.fetchOriginalImage(
                parameter: Self.parameter,
                cachePolicy: .returnCacheDataDontLoad,
                cacheStorage: .all,
                progressCacheStorage: .memory
            )
        }

        #expect(imageFetchWorker.fetchCount == 0)
    }

    @Test
    func returnCacheDataDontLoadReturnsCachedImage() async throws {
        let cachedImage: PlatformImage = try ImageFixtures.image(dimension: 11)
        let imageMemoryCache: DefaultImageMemoryCache = .init()

        imageMemoryCache.set(key: Self.memoryOriginalKey, image: cachedImage)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: try Self.makeFetchWorker(remoteDimension: 22),
            imageMemoryCache: imageMemoryCache
        )

        let output: PlatformImage = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .returnCacheDataDontLoad,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        #expect(output === cachedImage)
    }

    // MARK: Tests - Cache Writes
    @Test
    func writesFetchedImageToMemoryAndDisk() async throws {
        let imageDiskCache: RecordingDiskCache = .init()

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: try Self.makeFetchWorker(remoteDimension: 22),
            imageDiskCache: imageDiskCache
        )

        _ = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        try await imageDiskCache.waitForWrites(count: 1)

        #expect(repository.originalImageFromMemoryCache(parameter: Self.parameter) != nil)
        #expect(imageDiskCache.writeCount == 1)
    }

    @Test
    func skipsDiskWriteWhenStorageIsMemoryOnly() async throws {
        let imageDiskCache: RecordingDiskCache = .init()

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: try Self.makeFetchWorker(remoteDimension: 22),
            imageDiskCache: imageDiskCache
        )

        _ = try await repository.fetchOriginalImage(
            parameter: Self.parameter,
            cachePolicy: .useCache,
            cacheStorage: .memory,
            progressCacheStorage: .memory
        )

        // The write is detached, so a fetch of another image that does write is awaited behind it
        _ = try await repository.fetchOriginalImage(
            parameter: Self.controlParameter,
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory
        )

        try await Task.waitUntil {
            imageDiskCache.writtenParameters.contains(Self.controlParameter)
        }

        await Task.settle()

        #expect(imageDiskCache.writtenParameters == [Self.controlParameter])
    }

    // MARK: Tests - Resized
    @Test
    func returnsResizedMemoryHitWithoutFetching() async throws {
        let cachedImage: PlatformImage = try ImageFixtures.image(dimension: 11)
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 64)
        let imageMemoryCache: DefaultImageMemoryCache = .init()

        imageMemoryCache.set(key: Self.memoryResizedKey, image: cachedImage)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageMemoryCache: imageMemoryCache
        )

        let output: PlatformImage = try await repository.fetchResizedImage(
            parameter: Self.parameter,
            size: CGSize(dimension: 32),
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory,
            imageVariantCachingPolicy: .all
        )

        #expect(output === cachedImage)
        #expect(imageFetchWorker.fetchCount == 0)
    }

    @Test
    func buildsResizedImageFromCachedOriginalWithoutFetching() async throws {
        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(remoteDimension: 128)
        let imageMemoryCache: DefaultImageMemoryCache = try Self.makeMemoryCache(originalDimension: 64)

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageMemoryCache: imageMemoryCache
        )

        let output: PlatformImage = try await repository.fetchResizedImage(
            parameter: Self.parameter,
            size: CGSize(dimension: 32),
            cachePolicy: .useCache,
            cacheStorage: .all,
            progressCacheStorage: .memory,
            imageVariantCachingPolicy: .all
        )

        #expect(output.size == CGSize(dimension: 32))
        #expect(imageFetchWorker.fetchCount == 0)
    }

    @Test(
        arguments: [
            (
                imageVariantCachingPolicy: ImageRepositoryResizedImageVariantCachingPolicy.all,
                expectedCachesOriginal: true,
                expectedCachesResized: true
            ),
            (
                imageVariantCachingPolicy: ImageRepositoryResizedImageVariantCachingPolicy.original,
                expectedCachesOriginal: true,
                expectedCachesResized: false
            ),
            (
                imageVariantCachingPolicy: ImageRepositoryResizedImageVariantCachingPolicy.resized,
                expectedCachesOriginal: false,
                expectedCachesResized: true
            )
        ]
    )
    func cachesVariantsPerCachingPolicy(
        imageVariantCachingPolicy: ImageRepositoryResizedImageVariantCachingPolicy,
        expectedCachesOriginal: Bool,
        expectedCachesResized: Bool
    ) async throws {
        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: try Self.makeFetchWorker(remoteDimension: 64)
        )

        _ = try await repository.fetchResizedImage(
            parameter: Self.parameter,
            size: CGSize(dimension: 32),
            cachePolicy: .useCache,
            cacheStorage: .memory,
            progressCacheStorage: .memory,
            imageVariantCachingPolicy: imageVariantCachingPolicy
        )

        let originalSize: CGSize? = Self.originalSizeInMemory(of: repository)

        let resizedImage: PlatformImage? = repository.resizedImageFromMemoryCache(
            parameter: Self.parameter,
            size: CGSize(dimension: 32)
        )

        #expect((originalSize != nil) == expectedCachesOriginal)
        #expect((resizedImage != nil) == expectedCachesResized)
    }

    // MARK: Tests - Progress
    @Test
    func sharesOneFetchBetweenConcurrentRequests() async throws {
        let operation: HeldOperation = .init()

        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(
            remoteDimension: 22,
            operation: operation
        )

        let imageProgressMemoryCache: RecordingProgressCache = .init()

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker,
            imageProgressMemoryCache: imageProgressMemoryCache
        )

        let firstTask: Task<PlatformImage, any Error> = .init {
            try await Self.fetchOriginalImage(repository: repository, progressCacheStorage: .memory)
        }

        try await operation.waitForCall(count: 1)

        let secondTask: Task<PlatformImage, any Error> = .init {
            try await Self.fetchOriginalImage(repository: repository, progressCacheStorage: .memory)
        }

        try await Task.waitUntil { imageProgressMemoryCache.runCount == 2 }
        await Task.settle()

        operation.succeed()

        #expect(try await firstTask.value.size == CGSize(dimension: 22))
        #expect(try await secondTask.value.size == CGSize(dimension: 22))
        #expect(imageFetchWorker.fetchCount == 1)
    }

    @Test
    func fetchesPerRequestWithoutProgressCacheStorage() async throws {
        let operation: HeldOperation = .init()

        let imageFetchWorker: RecordingFetchWorker = try Self.makeFetchWorker(
            remoteDimension: 22,
            operation: operation
        )

        let repository: DefaultImageRepository = Self.makeRepository(
            imageFetchWorker: imageFetchWorker
        )

        let firstTask: Task<PlatformImage, any Error> = .init {
            try await Self.fetchOriginalImage(repository: repository, progressCacheStorage: nil)
        }

        let secondTask: Task<PlatformImage, any Error> = .init {
            try await Self.fetchOriginalImage(repository: repository, progressCacheStorage: nil)
        }

        try await operation.waitForCall(count: 2)
        operation.succeed()

        _ = try await firstTask.value
        _ = try await secondTask.value

        #expect(imageFetchWorker.fetchCount == 2)
    }

    // MARK: Helpers
    private static func makeRepository(
        imageFetchWorker: RecordingFetchWorker,
        imageMemoryCache: DefaultImageMemoryCache = .init(),
        imageDiskCache: RecordingDiskCache = .init(),
        imageProgressMemoryCache: DefaultImageProgressMemoryCache = .init()
    ) -> DefaultImageRepository {
        .init(
            imageFetchWorker: imageFetchWorker,
            imageMemoryCache: imageMemoryCache,
            imageDiskCache: imageDiskCache,
            imageProgressMemoryCache: imageProgressMemoryCache
        )
    }

    private static func fetchOriginalImage(
        repository: DefaultImageRepository,
        progressCacheStorage: ImageRepositoryProgressCacheStorage?
    ) async throws -> PlatformImage {
        try await repository.fetchOriginalImage(
            parameter: parameter,
            cachePolicy: .reloadIgnoringCache,
            cacheStorage: .memory,
            progressCacheStorage: progressCacheStorage
        )
    }

    private static func makeFetchWorker(
        remoteDimension: CGFloat,
        operation: HeldOperation? = nil
    ) throws -> RecordingFetchWorker {
        .init(
            remoteImage: try ImageFixtures.image(dimension: remoteDimension),
            operation: operation
        )
    }

    private static func makeMemoryCache(originalDimension: CGFloat) throws -> DefaultImageMemoryCache {
        let imageMemoryCache: DefaultImageMemoryCache = .init()

        imageMemoryCache.set(
            key: memoryOriginalKey,
            image: try ImageFixtures.image(dimension: originalDimension)
        )

        return imageMemoryCache
    }

    private static func makeDiskCache(originalDimension: CGFloat) throws -> RecordingDiskCache {
        let imageDiskCache: RecordingDiskCache = .init()

        imageDiskCache.seedOriginal(
            parameter: parameter,
            image: try ImageFixtures.image(dimension: originalDimension)
        )

        return imageDiskCache
    }

    private static func originalSizeInMemory(of repository: DefaultImageRepository) -> CGSize? {
        repository.originalImageFromMemoryCache(parameter: parameter)?.size
    }

    // MARK: Fixtures
    private static let parameter: ImageRepositoryParameter = .remote(
        url: #url("https://example.com/image.jpg")
    )

    private static let controlParameter: ImageRepositoryParameter = .remote(
        url: #url("https://example.com/control.jpg")
    )

    private static let memoryOriginalKey: ImageMemoryCacheOriginalKey = .init(parameter: parameter)

    private static let memoryResizedKey: ImageMemoryCacheResizedKey = .init(
        parameter: parameter,
        size: CGSize(dimension: 32)
    )

    private static func imageData() throws -> Data {
        try #require(try ImageFixtures.image(dimension: 10).jpegData(compressionQuality: 1))
    }

    // MARK: Types
    // Serves `remoteImage` for a remote fetch, and holds it until `operation` is released
    nonisolated private final class RecordingFetchWorker:
        DefaultImageRepositoryFetchWorker,
        @unchecked Sendable
    {
        // MARK: Properties
        private let remoteImage: PlatformImage
        private let operation: HeldOperation?

        private let lock: OSAllocatedUnfairLock<State> = .init(initialState: State())

        var fetchCount: Int { lock.withLock { $0.fetchCount } }
        var didFetchOnMainThread: Bool? { lock.withLock { $0.didFetchOnMainThread } }

        // MARK: Initializers
        init(
            remoteImage: PlatformImage,
            operation: HeldOperation? = nil
        ) {
            self.remoteImage = remoteImage
            self.operation = operation

            super.init()
        }

        // MARK: Operations
        override func fetchImage(data: Data) async throws -> PlatformImage {
            lock.withLock { state in
                state.fetchCount += 1
                state.didFetchOnMainThread = Thread.isMainThread
            }

            return try await super.fetchImage(data: data)
        }

        override func fetchRemoteImage(url: URL) async throws -> PlatformImage {
            lock.withLock { state in
                state.fetchCount += 1
            }

            if let operation {
                _ = try await operation.run(0)
            }

            return remoteImage
        }

        // MARK: Types
        nonisolated private struct State {
            var fetchCount: Int = 0
            var didFetchOnMainThread: Bool?
        }
    }

    // Keeps the images it's given, and counts the writes, which arrive from a detached task
    nonisolated private final class RecordingDiskCache:
        MockImageDiskCache,
        @unchecked Sendable
    {
        // MARK: Properties
        private let lock: OSAllocatedUnfairLock<State> = .init(initialState: State())

        private let writeStream: AsyncStream<Void>
        private let writeContinuation: AsyncStream<Void>.Continuation

        var didReadOnMainThread: Bool? { lock.withLock { $0.didReadOnMainThread } }
        var didWriteOnMainThread: Bool? { lock.withLock { $0.didWriteOnMainThread } }
        var writeCount: Int { lock.withLock { $0.writtenParameters.count } }
        var writtenParameters: [ImageRepositoryParameter] { lock.withLock { $0.writtenParameters } }

        // MARK: Initializers
        override init() {
            let (stream, continuation): (AsyncStream<Void>, AsyncStream<Void>.Continuation) =
                AsyncStream.makeStream()

            self.writeStream = stream
            self.writeContinuation = continuation

            super.init()
        }

        // MARK: Operations
        func seedOriginal(parameter: ImageRepositoryParameter, image: PlatformImage) {
            lock.withLock { $0.originalImages[parameter] = image }
        }

        func waitForWrites(count: Int) async throws {
            try await withTimeout(of: Void.self, timeout: .seconds(5)) { [writeStream] in
                var receivedCount: Int = 0

                for await _ in writeStream {
                    receivedCount += 1

                    if receivedCount >= count { return }
                }
            }
        }

        override func get(key: ImageDiskCacheOriginalKey) -> PlatformImage? {
            lock.withLock { state in
                state.didReadOnMainThread = Thread.isMainThread

                return state.originalImages[key.parameter]
            }
        }

        override func get(key: ImageDiskCacheResizedKey) -> PlatformImage? {
            nil
        }

        override func set(key: ImageDiskCacheOriginalKey, image: PlatformImage) {
            lock.withLock { state in
                state.didWriteOnMainThread = Thread.isMainThread
                state.writtenParameters.append(key.parameter)
            }

            writeContinuation.yield()
        }

        override func set(key: ImageDiskCacheResizedKey, image: PlatformImage) {
            lock.withLock { state in
                state.didWriteOnMainThread = Thread.isMainThread
                state.writtenParameters.append(key.parameter)
            }

            writeContinuation.yield()
        }

        // MARK: Types
        nonisolated private struct State {
            var originalImages: [ImageRepositoryParameter: PlatformImage] = [:]
            var didReadOnMainThread: Bool?
            var didWriteOnMainThread: Bool?
            var writtenParameters: [ImageRepositoryParameter] = []
        }
    }

    nonisolated private final class RecordingProgressCache:
        DefaultImageProgressMemoryCache,
        @unchecked Sendable
    {
        // MARK: Properties
        private let lock: OSAllocatedUnfairLock<Int> = .init(initialState: 0)

        var runCount: Int { lock.withLock { $0 } }

        // MARK: Operations
        override func run(
            key: ImageProgressMemoryCacheOriginalKey,
            operation: @Sendable @escaping () async throws -> PlatformImage
        ) async throws -> PlatformImage {
            lock.withLock { $0 += 1 }

            return try await super.run(key: key, operation: operation)
        }
    }
}
