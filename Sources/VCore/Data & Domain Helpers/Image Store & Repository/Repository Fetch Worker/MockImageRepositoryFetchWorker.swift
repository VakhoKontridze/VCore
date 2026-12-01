//
//  MockImageRepositoryFetchWorker.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

public import SwiftUI
#if !os(watchOS)
public import Photos
#endif
#if !os(tvOS)
public import PhotosUI
#endif

/// Mock worker that fetches images for `ImageRepository`.
nonisolated open class MockImageRepositoryFetchWorker: ImageRepositoryFetchWorker, @unchecked Sendable {
    // MARK: Properties - Images
    private let image: PlatformImage? = .init(
        size: CGSize(dimension: 500),
        color: {
#if os(watchOS)
            UIColor.blue
#else
            PlatformColor.systemBlue
#endif
        }()
    )

    // MARK: Properties - Dependencies
    private let defaultFetchWorker: DefaultImageRepositoryFetchWorker

    // MARK: Initializers
    /// Initializes `MockImageRepositoryFetchWorker`.
    public init() {
        self.defaultFetchWorker = DefaultImageRepositoryFetchWorker()
    }

    // MARK: Operations
    open func fetchImage(
        image: PlatformImage
    ) async throws -> PlatformImage {
        try await defaultFetchWorker.fetchImage(image: image)
    }

    open func fetchImage(
        data: Data
    ) async throws -> PlatformImage {
        try await defaultFetchWorker.fetchImage(data: data)
    }

    open func fetchAssetImage(
        name: String,
        bundle: Bundle?
    ) async throws -> PlatformImage {
        try await defaultFetchWorker.fetchAssetImage(
            name: name,
            bundle: bundle
        )
    }

    open func fetchLocalImage(
        url: URL
    ) async throws -> PlatformImage {
        try await defaultFetchWorker.fetchLocalImage(url: url)
    }

    // swiftlint:disable async_without_await unused_parameter - Signatures are fixed by `ImageRepositoryFetchWorker`
    open func fetchRemoteImage(
        url: URL
    ) async throws -> PlatformImage {
        try fetchImage()
    }

#if !os(watchOS)
    open func fetchPhotoImage(
        asset: PHAsset
    ) async throws -> PlatformImage {
        try fetchImage()
    }
#endif

#if !os(tvOS)
    open func fetchPhotoImage(
        item: PhotosPickerItem
    ) async throws -> PlatformImage {
        try fetchImage()
    }
#endif

#if !os(watchOS)
    open func fetchPhotoImage(
        assetIdentifier: String
    ) async throws -> PlatformImage {
        try fetchImage()
    }
#endif
    // swiftlint:enable async_without_await unused_parameter

    // MARK: Helpers
    private func fetchImage() throws -> PlatformImage {
        guard
            let image
        else {
            throw ImageRepositoryError.failedToCreateImage
        }

        return image
    }
}
