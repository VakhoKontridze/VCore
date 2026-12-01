//
//  ImageRepository.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

public import SwiftUI
#if canImport(UIKit)
public import UIKit
#elseif canImport(AppKit)
public import AppKit
#endif
#if os(watchOS)
import ImageIO
#endif
#if !os(watchOS)
public import Photos
#endif
#if !os(tvOS) && !os(watchOS)
public import PhotosUI
#endif
import CryptoKit

/// Image repository.
///
/// `parameter` specifies where image comes from.
/// For instance, `local` or `remote`.
///
/// `size` determines wether image is treated as "original or "resized".
///
/// `cachePolicy` specifies if and how the cache is hit.
/// For instance, `reloadIgnoringCache` or `returnCacheDataDontLoad`.
///
/// `cacheStorage` specifies where image is read from and written to.
/// For instance, `memory`, `disk`, or various combinations.
///
/// `progressCacheStorage` specifies where progress is written to.
/// For instance, `memory`.
///
/// `imageVariantCachingPolicy` specifies what gets cached.
/// For instance, `original`,  `resized`, or various combinations.
///
/// Fetch worker and caches are passed to a conforming type's initializer, and are reached only through its operations.
nonisolated public protocol ImageRepository: AnyObject, Sendable {
    // MARK: Operations - Fetch
    /// Fetches original image.
    func fetchOriginalImage(
        parameter: ImageRepositoryParameter,
        cachePolicy: ImageRepositoryCachePolicy,
        cacheStorage: ImageRepositoryCacheStorage,
        progressCacheStorage: ImageRepositoryProgressCacheStorage?
    ) async throws -> PlatformImage

    /// Fetches resized image.
    func fetchResizedImage(
        parameter: ImageRepositoryParameter,
        size: CGSize,
        cachePolicy: ImageRepositoryCachePolicy,
        cacheStorage: ImageRepositoryCacheStorage,
        progressCacheStorage: ImageRepositoryProgressCacheStorage?,
        imageVariantCachingPolicy: ImageRepositoryResizedImageVariantCachingPolicy
    ) async throws -> PlatformImage

    // MARK: Operations - Memory Cache
    /// Returns original image from memory cache, if present.
    func originalImageFromMemoryCache(
        parameter: ImageRepositoryParameter
    ) -> PlatformImage?

    /// Returns resized image from memory cache, if present.
    func resizedImageFromMemoryCache(
        parameter: ImageRepositoryParameter,
        size: CGSize
    ) -> PlatformImage?

    // MARK: Operations - Copy
    /// Copies original image and all of its resized images in memory and disk caches from one parameter to another.
    func copyImagesInCache(
        sourceParameter: ImageRepositoryParameter,
        destinationParameter: ImageRepositoryParameter
    )

    // MARK: Operations - Delete
    /// Deletes original image from memory and disk caches, and cancels its in-flight fetch.
    func deleteOriginalImageFromCache(
        parameter: ImageRepositoryParameter
    )

    /// Deletes resized image from memory and disk caches, and cancels its in-flight fetch.
    ///
    /// If `deleteAllSizes` is `true`, every resized image of the parameter is deleted.
    func deleteResizedImageFromCache(
        parameter: ImageRepositoryParameter,
        size: CGSize,
        deleteAllSizes: Bool
    )

    /// Deletes all images from caches, and cancels in-flight fetches.
    ///
    /// A `nil` cache type leaves that cache untouched.
    func deleteAllImagesFromCache(
        imageMemoryCacheType: ImageMemoryCacheCacheType?,
        imageDiskCacheType: ImageDiskCacheCacheType?,
        imageProgressMemoryCacheType: ImageProgressMemoryCacheCacheType?
    )

    // MARK: Operations - Eviction
    /// Evicts images from disk cache, if it exceeds its limits.
    ///
    /// Enumerates and deletes files, so it should be called off the main actor.
    func evictDiskCacheIfNeeded()
}

/// Paremeter.
nonisolated public struct ImageRepositoryParameter: Hashable, Sendable {
    // MARK: Properties
    let storage: Storage

    // MARK: Initializers
    private init(
        _ storage: Storage
    ) {
        self.storage = storage
    }

    /// Image
    public static func image(
        image: PlatformImage
    ) -> Self {
        .init(
            .image(
                image: image
            )
        )
    }

    /// Data.
    public static func data(
        data: Data
    ) -> Self {
        .init(
            .data(
                data: data
            )
        )
    }

    /// Asset from `Bundle`.
    public static func asset(
        name: String,
        bundle: Bundle? = nil
    ) -> Self {
        .init(
            .asset(
                name: name,
                bundle: bundle
            )
        )
    }

    /// Local image.
    public static func local(
        url: URL
    ) -> Self {
        .init(
            .local(
                url: url
            )
        )
    }

    /// Remote image.
    public static func remote(
        url: URL
    ) -> Self {
        .init(
            .remote(
                url: url
            )
        )
    }

#if !os(watchOS)
    /// `Photos` asset.
    public static func photo(
        asset: PHAsset
    ) -> Self {
        .init(
            .photo_Asset(
                asset: asset
            )
        )
    }
#endif

#if !os(tvOS) && !os(watchOS)
    /// `Photos` item.
    public static func photo(
        item: PhotosPickerItem
    ) -> Self {
        .init(
            .photo_Item(
                item: item
            )
        )
    }
#endif

#if !os(watchOS)
    /// `Photos` asset identifier.
    public static func photo(
        assetIdentifier: String
    ) -> Self {
        .init(
            .photo_AssetIdentifier(
                assetIdentifier: assetIdentifier
            )
        )
    }
#endif

    // MARK: Properties
    /// Cost of caching image.
    public var cacheCost: Int {
        switch storage {
        case .image(let image):
            return image.cacheCost

        case .data(let data):
            // Attempts a cheap header parse to get dimensions without full decode
            if
                let source: CGImageSource = CGImageSourceCreateWithData(data as CFData, nil),
                let props: [CFString: Any] = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                let width: Int = props[kCGImagePropertyPixelWidth] as? Int,
                let height: Int = props[kCGImagePropertyPixelHeight] as? Int
            {
                return
                    width *
                    height *
                    4
            }

            return data.count

        case .asset:
            // Named assets are bundled resources.
            // They don't have a meaningful byte cost until decoded.
            // And `CGFloat` pixel dimensions aren't available without loading.
            return 0

        case .local(let url):
            let resourceValues: URLResourceValues? = try? url.resourceValues(forKeys: [.fileSizeKey])
            let fileSize: Int? = resourceValues?.fileSize

            return fileSize ?? 0

        case .remote:
            // No way to know
            return 0

#if !os(watchOS)
        case .photo_Asset(let asset):
            return Int(
                CGFloat(asset.pixelWidth) *
                CGFloat(asset.pixelHeight) *
                4
            )
#endif

#if !os(tvOS) && !os(watchOS)
        case .photo_Item:
            // No way to know
            return 0
#endif

#if !os(watchOS)
        case .photo_AssetIdentifier:
            // No way to know
            return 0
#endif
        }
    }

    /// A stable, launch-invariant string that uniquely identifies this parameter for use as a disk cache key component.
    ///
    /// Unlike `Hasher`, this value is consistent across app launches and is
    /// safe to use in filenames (before `SHA256` hashing in `ImageDiskCache`).
    public var diskIdentifier: String? {
        switch storage {
        case .image:
            return nil

        case .data(let data):
            // Raw hex, as `ImageDiskCache` will SHA256 this along with everything else
            let hex: String = data.withUnsafeBytes { bytes -> String in
                var hasher: SHA256 = .init()
                hasher.update(bufferPointer: bytes)

                return hasher
                    .finalize()
                    .map { String(format: "%02x", $0) }
                    .joined()
            }

            return "data_\(hex)"

        case .asset(let name, let bundle):
            let bundleID: String =
                bundle?.bundleIdentifier ??
                Bundle.main.bundleIdentifier ??
                "main"

            return "asset_\(bundleID)_\(name)"

        case .local(let url):
            // Absolute URL string, so that schemes carrying identity outside the path -- such as
            // `ipod-library` -- stay distinct. `ImageDiskCache` SHA256s this, so length doesn't matter.
            return "local_\(url.absoluteString)"

        case .remote(let url):
            // Absolute URL string, with -- scheme, host, path, query -- all included
            return "remote_\(url.absoluteString)"

#if !os(watchOS)
        case .photo_Asset(let asset):
            return "photo_asset_\(asset.localIdentifier)"
#endif

#if !os(tvOS) && !os(watchOS)
        case .photo_Item(let item):
            guard
                let itemIdentifier: String = item.itemIdentifier
            else {
                return nil
            }

            return "photo_item_\(itemIdentifier)"
#endif

#if !os(watchOS)
        case .photo_AssetIdentifier(let identifier):
            return "photo_assetid_\(identifier)"
#endif
        }
    }

    // MARK: Types
    nonisolated enum Storage: Hashable {
        case image(image: PlatformImage)
        case data(data: Data)
        case asset(name: String, bundle: Bundle?)
        case local(url: URL)
        case remote(url: URL)
#if !os(watchOS)
        case photo_Asset(asset: PHAsset)
#endif
#if !os(tvOS) && !os(watchOS)
        case photo_Item(item: PhotosPickerItem)
#endif
#if !os(watchOS)
        case photo_AssetIdentifier(assetIdentifier: String)
#endif
    }
}

/// Cache policy.
nonisolated public enum ImageRepositoryCachePolicy: Sendable {
    // MARK: Cases
    /// Reads image from cache, or fetches it.
    case useCache

    /// Always fetches image, bypassing the cache.
    case reloadIgnoringCache

    /// Always reads image from cache.
    case returnCacheDataDontLoad

    // MARK: Properties
    var readsFromCache: Bool {
        switch self {
        case .useCache: true
        case .reloadIgnoringCache: false
        case .returnCacheDataDontLoad: true
        }
    }

    var fetches: Bool {
        switch self {
        case .useCache: true
        case .reloadIgnoringCache: true
        case .returnCacheDataDontLoad: false
        }
    }

    // MARK: Initializers
    /// Default value.
    public static var `default`: Self { .useCache }
}

/// Cache storage.
@OptionSetRepresentation
nonisolated public struct ImageRepositoryCacheStorage: Sendable {
    // MARK: Options
    nonisolated private enum Options: Int {
        case memory
        case disk
    }

    // MARK: Initializers
    /// Default value.
    public static var `default`: Self { .all }
}

/// Progress cache storage.
nonisolated public enum ImageRepositoryProgressCacheStorage: Sendable {
    // MARK: Cases
    /// Memory.
    case memory

    // MARK: Initializers
    /// Default value.
    public static var `default`: Self { .memory }
}

/// Resized image variant caching policy.
@OptionSetRepresentation
nonisolated public struct ImageRepositoryResizedImageVariantCachingPolicy: Sendable {
    // MARK: Options
    nonisolated private enum Options: Int {
        case original
        case resized
    }

    // MARK: Initializers
    /// Default value.
    public static var `default`: Self { .all }
}
