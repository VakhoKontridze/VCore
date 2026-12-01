//
//  MockImageRepository.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

#if canImport(UIKit)
public import UIKit
#elseif canImport(AppKit)
public import AppKit
#endif

/// Mock image repository.
nonisolated open class MockImageRepository: ImageRepository, @unchecked Sendable {
    // MARK: Properties - Dependencies
    private let imageFetchWorker: any ImageRepositoryFetchWorker
    private let imageMemoryCache: any ImageMemoryCache
    private let imageDiskCache: any ImageDiskCache
    private let imageProgressMemoryCache: any ImageProgressMemoryCache

    // MARK: Initializers
    /// Initializes `MockImageRepository`.
    public init(
        imageFetchWorker: any ImageRepositoryFetchWorker,
        imageMemoryCache: any ImageMemoryCache,
        imageDiskCache: any ImageDiskCache,
        imageProgressMemoryCache: any ImageProgressMemoryCache
    ) {
        self.imageFetchWorker = imageFetchWorker
        self.imageMemoryCache = imageMemoryCache
        self.imageDiskCache = imageDiskCache
        self.imageProgressMemoryCache = imageProgressMemoryCache
    }

    // MARK: Operations - Fetch
    /// Fetches original image.
    open func fetchOriginalImage(
        parameter: ImageRepositoryParameter,
        cachePolicy: ImageRepositoryCachePolicy,
        cacheStorage: ImageRepositoryCacheStorage,
        progressCacheStorage: ImageRepositoryProgressCacheStorage?
    ) async throws -> PlatformImage {
        try await fetchImage(parameter: parameter)
    }

    /// Fetches resized image.
    open func fetchResizedImage(
        parameter: ImageRepositoryParameter,
        size: CGSize,
        cachePolicy: ImageRepositoryCachePolicy,
        cacheStorage: ImageRepositoryCacheStorage,
        progressCacheStorage: ImageRepositoryProgressCacheStorage?,
        imageVariantCachingPolicy: ImageRepositoryResizedImageVariantCachingPolicy
    ) async throws -> PlatformImage {
        try await fetchImage(parameter: parameter)
    }

    // MARK: Operations - Memory Cache
    /// Returns original image from memory cache, if present.
    open func originalImageFromMemoryCache(
        parameter: ImageRepositoryParameter
    ) -> PlatformImage? {
        imageMemoryCache.get(
            key: ImageMemoryCacheOriginalKey(
                parameter: parameter
            )
        )
    }

    /// Returns resized image from memory cache, if present.
    open func resizedImageFromMemoryCache(
        parameter: ImageRepositoryParameter,
        size: CGSize
    ) -> PlatformImage? {
        imageMemoryCache.get(
            key: ImageMemoryCacheResizedKey(
                parameter: parameter,
                size: size
            )
        )
    }

    // MARK: Operations - Copy
    /// Copies original image and all of its resized images in memory and disk caches from one parameter to another.
    open func copyImagesInCache(
        sourceParameter: ImageRepositoryParameter,
        destinationParameter: ImageRepositoryParameter
    ) {
        imageMemoryCache.copy(
            sourceParameter: sourceParameter,
            destinationParameter: destinationParameter
        )

        imageDiskCache.copy(
            sourceParameter: sourceParameter,
            destinationParameter: destinationParameter
        )
    }

    // MARK: Operations - Delete
    /// Deletes original image from memory and disk caches, and cancels its in-flight fetch.
    open func deleteOriginalImageFromCache(
        parameter: ImageRepositoryParameter
    ) {
        imageMemoryCache.delete(
            key: ImageMemoryCacheOriginalKey(
                parameter: parameter
            )
        )

        imageDiskCache.delete(
            key: ImageDiskCacheOriginalKey(
                parameter: parameter
            )
        )

        imageProgressMemoryCache.cancel(
            key: ImageProgressMemoryCacheOriginalKey(
                parameter: parameter
            )
        )
    }

    /// Deletes resized image from memory and disk caches, and cancels its in-flight fetch.
    open func deleteResizedImageFromCache(
        parameter: ImageRepositoryParameter,
        size: CGSize,
        deleteAllSizes: Bool
    ) {
        imageMemoryCache.delete(
            key: ImageMemoryCacheResizedKey(
                parameter: parameter,
                size: size
            ),
            deleteAllSizes: deleteAllSizes
        )

        imageDiskCache.delete(
            key: ImageDiskCacheResizedKey(
                parameter: parameter,
                size: size
            ),
            deleteAllSizes: deleteAllSizes
        )

        imageProgressMemoryCache.cancel(
            key: ImageProgressMemoryCacheResizedKey(
                parameter: parameter,
                size: size
            ),
            cancelAllSizes: deleteAllSizes
        )
    }

    /// Deletes all images from caches, and cancels in-flight fetches.
    open func deleteAllImagesFromCache(
        imageMemoryCacheType: ImageMemoryCacheCacheType?,
        imageDiskCacheType: ImageDiskCacheCacheType?,
        imageProgressMemoryCacheType: ImageProgressMemoryCacheCacheType?
    ) {
        if let imageMemoryCacheType {
            imageMemoryCache.deleteAll(
                type: imageMemoryCacheType
            )
        }

        if let imageDiskCacheType {
            imageDiskCache.deleteAll(
                type: imageDiskCacheType
            )
        }

        if let imageProgressMemoryCacheType {
            imageProgressMemoryCache.cancelAll(
                type: imageProgressMemoryCacheType
            )
        }
    }

    // MARK: Operations - Eviction
    /// Evicts images from disk cache, if it exceeds its limits.
    open func evictDiskCacheIfNeeded() {
        imageDiskCache.evictIfNeeded()
    }

    // MARK: Helpers
    private func fetchImage(
        parameter: ImageRepositoryParameter,
    ) async throws -> PlatformImage {
        switch parameter.storage {
        case .image(let image):
            try await imageFetchWorker.fetchImage(image: image)

        case .data(let data):
            try await imageFetchWorker.fetchImage(data: data)

        case .asset(let name, let bundle):
            try await imageFetchWorker.fetchAssetImage(name: name, bundle: bundle)

        case .local(let url):
            try await imageFetchWorker.fetchLocalImage(url: url)

        case .remote(let url):
            try await imageFetchWorker.fetchRemoteImage(url: url)

#if !os(watchOS)
        case .photo_Asset(let asset):
            try await imageFetchWorker.fetchPhotoImage(asset: asset)
#endif

#if !os(tvOS) && !os(watchOS)
        case .photo_Item(let item):
            try await imageFetchWorker.fetchPhotoImage(item: item)
#endif

#if !os(watchOS)
        case .photo_AssetIdentifier(let assetIdentifier):
            try await imageFetchWorker.fetchPhotoImage(assetIdentifier: assetIdentifier)
#endif
        }
    }
}
