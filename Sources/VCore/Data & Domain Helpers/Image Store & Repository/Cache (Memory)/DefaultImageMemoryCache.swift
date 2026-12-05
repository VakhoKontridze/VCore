//
//  DefaultImageMemoryCache.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

#if canImport(UIKit)
public import UIKit
#elseif canImport(AppKit)
public import AppKit
#endif
import os

/// Default image memory cache.
nonisolated open class DefaultImageMemoryCache: ImageMemoryCache, @unchecked Sendable {
    // MARK: Properties
    private let lock: OSAllocatedUnfairLock<State>

    // MARK: Initializers
    /// Initializes `DefaultImageMemoryCache`.
    public init(
        cacheOriginalConfiguration: Configuration = .defaultMemoryOriginal,
        cacheResizedConfiguration: Configuration = .defaultMemoryResized
    ) {
        self.lock = OSAllocatedUnfairLock(
            uncheckedState: State( // Unchecked, as `NSCache` isn't `Sendable`
                originalCache: {
                    let cache: NSCache<ImageMemoryCacheOriginalKey, PlatformImage> = .init()
                    cache.countLimit = cacheOriginalConfiguration.countLimit
                    cache.totalCostLimit = cacheOriginalConfiguration.totalCostLimit
                    return cache
                }(),
                resizedCache: {
                    let cache: NSCache<ImageMemoryCacheResizedKey, PlatformImage> = .init()
                    cache.countLimit = cacheResizedConfiguration.countLimit
                    cache.totalCostLimit = cacheResizedConfiguration.totalCostLimit
                    return cache
                }()
            )
        )
    }

    // MARK: Operations - Get
    /// Gets original image.
    open func get(
        key: ImageMemoryCacheOriginalKey
    ) -> PlatformImage? {
        lock.withLockUnchecked { state in
            state.originalCache.object(forKey: key)
        }
    }

    /// Gets resized image.
    open func get(
        key: ImageMemoryCacheResizedKey
    ) -> PlatformImage? {
        lock.withLockUnchecked { state in
            state.resizedCache.object(forKey: key)
        }
    }

    // MARK: Operations - Set
    /// Sets original image.
    open func set(
        key: ImageMemoryCacheOriginalKey,
        image: PlatformImage
    ) {
        lock.withLockUnchecked { state in
            state.originalCache.setObject(image, forKey: key, cost: image.cacheCost)
            state.originalCacheKeys.insert(key)
        }
    }

    /// Sets resized image.
    open func set(
        key: ImageMemoryCacheResizedKey,
        image: PlatformImage
    ) {
        lock.withLockUnchecked { state in
            state.resizedCache.setObject(image, forKey: key, cost: image.cacheCost)
            state.resizedCacheKeys.insert(key)
        }
    }

    // MARK: Operations - Delete
    /// Deletes original image.
    open func delete(
        key: ImageMemoryCacheOriginalKey
    ) {
        lock.withLockUnchecked { state in
            state.originalCache.removeObject(forKey: key)
            state.originalCacheKeys.remove(key)
        }
    }

    /// Deletes resized image.
    open func delete(
        key: ImageMemoryCacheResizedKey,
        deleteAllSizes: Bool
    ) {
        lock.withLockUnchecked { state in
            if deleteAllSizes {
                let keys: [ImageMemoryCacheResizedKey] = state.resizedCacheKeys.filter { $0.parameter == key.parameter }

                for key in keys {
                    state.resizedCache.removeObject(forKey: key)
                    state.resizedCacheKeys.remove(key)
                }

            } else {
                state.resizedCache.removeObject(forKey: key)
                state.resizedCacheKeys.remove(key)
            }
        }
    }

    // MARK: Operations - Delete All
    /// Deletes all images.
    open func deleteAll(
        type: ImageMemoryCacheCacheType
    ) {
        lock.withLockUnchecked { state in
            if type.contains(.original) {
                state.originalCache.removeAllObjects()
                state.originalCacheKeys.removeAll()
            }

            if type.contains(.resized) {
                state.resizedCache.removeAllObjects()
                state.resizedCacheKeys.removeAll()
            }
        }
    }

    // MARK: Operations - Copy
    /// Copies original image and all of its resized images from one parameter to another.
    open func copy(
        sourceParameter: ImageRepositoryParameter,
        destinationParameter: ImageRepositoryParameter
    ) {
        lock.withLockUnchecked { state in
            if
                let image: PlatformImage = state.originalCache.object(
                    forKey: ImageMemoryCacheOriginalKey(parameter: sourceParameter)
                )
            {
                let destinationKey: ImageMemoryCacheOriginalKey = .init(
                    parameter: destinationParameter
                )

                state.originalCache.setObject(image, forKey: destinationKey, cost: image.cacheCost)
                state.originalCacheKeys.insert(destinationKey)
            }

            let sourceKeys: [ImageMemoryCacheResizedKey] = state.resizedCacheKeys.filter { $0.parameter == sourceParameter }

            for sourceKey in sourceKeys {
                guard
                    let image: PlatformImage = state.resizedCache.object(forKey: sourceKey)
                else {
                    continue
                }

                let destinationKey: ImageMemoryCacheResizedKey = .init(
                    parameter: destinationParameter,
                    width: sourceKey.width,
                    height: sourceKey.height
                )

                state.resizedCache.setObject(image, forKey: destinationKey, cost: image.cacheCost)
                state.resizedCacheKeys.insert(destinationKey)
            }
        }
    }

    // MARK: Types
    nonisolated private struct State {
        let originalCache: NSCache<ImageMemoryCacheOriginalKey, PlatformImage>
        var originalCacheKeys: Set<ImageMemoryCacheOriginalKey> = []

        let resizedCache: NSCache<ImageMemoryCacheResizedKey, PlatformImage>
        var resizedCacheKeys: Set<ImageMemoryCacheResizedKey> = []
    }
}
