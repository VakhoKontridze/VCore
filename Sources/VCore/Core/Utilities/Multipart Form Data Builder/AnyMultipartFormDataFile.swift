//
//  AnyMultipartFormDataFile.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 01.08.25.
//

import Foundation

/// Type that can be passed to `MultipartFormDataBuilder`.
///
/// `MultipartFormDataFile`, `Dictionary` with a value of `AnyMultipartFormDataFile`, and `Array` of `AnyMultipartFormDataFile` all conform to this `protocol`.
/// This allows `MultipartFormDataBuilder` to effectively send a single item, `Dictionary`, `Array`, combination, or a nested structure of each other.
///
/// Files passed to `MultipartFormDataBuilder` via `Dictionary` will have joined names,
/// while those passed via `Array` will be enumerated using indexes.
///
///     let files: [String: (any AnyMultipartFormDataFile)?] = [
///         "main_image": MultipartFormDataFile(mimeType: "image/jpeg", data: mainImageData),
///
///         "gallery": [
///             "thumbnail": MultipartFormDataFile(mimeType: "image/jpeg", data: thumbnailData),
///
///             "small_images": [
///                 MultipartFormDataFile(mimeType: "image/jpeg", data: smallImage1Data),
///                 MultipartFormDataFile(mimeType: "image/jpeg", data: smallImage2Data)
///             ],
///
///             "large_images": [
///                 MultipartFormDataFile(filename: "large-image-1.jpg", mimeType: "image/jpeg", data: largeImage1Data),
///                 MultipartFormDataFile(filename: "large-image-2.jpg", mimeType: "image/jpeg", data: largeImage2Data)
///             ]
///         ]
///     ]
///
/// Name and filenames generated once `MultipartFormDataBuilder` executes `build` method are:
///
///     ... name=\"main_image\"; filename=\"main_image.jpeg\" ...
///     ... name=\"gallery[thumbnail]\"; filename=\"gallery[thumbnail].jpeg\" ...
///     ... name=\"gallery[small_images][0]\"; filename=\"gallery[small_images][0].jpeg\" ...
///     ... name=\"gallery[small_images][1]\"; filename=\"gallery[small_images][1].jpeg\" ...
///     ... name=\"gallery[large_images][0]\"; filename=\"large-image-1.jpg\" ...
///     ... name=\"gallery[large_images][1]\"; filename=\"large-image-2.jpg\" ...
///
/// Custom type can conform to this `protocol` by returning the files that it's made of.
///
///     struct Avatar: AnyMultipartFormDataFile {
///         let data: Data
///
///         func files(key: String) -> [(key: String, file: MultipartFormDataFile)] {
///             [
///                 (key, MultipartFormDataFile(mimeType: "image/jpeg", data: data))
///             ]
///         }
///     }
///
/// For additional info, refer to `MultipartFormDataBuilder`.
nonisolated public protocol AnyMultipartFormDataFile {
    /// Returns files that will be sent, alongside the keys that they will be sent with.
    ///
    /// `key` is the one that the object itself is placed under.
    func files(key: String) -> [(key: String, file: MultipartFormDataFile)]
}

nonisolated extension MultipartFormDataFile: AnyMultipartFormDataFile {
    public func files(key: String) -> [(key: String, file: MultipartFormDataFile)] {
        [(key, self)]
    }
}

nonisolated extension Optional: AnyMultipartFormDataFile where Wrapped == any AnyMultipartFormDataFile {
    public func files(key: String) -> [(key: String, file: MultipartFormDataFile)] {
        self?.files(key: key) ?? []
    }
}

nonisolated extension Array: AnyMultipartFormDataFile where Element == (any AnyMultipartFormDataFile)? {
    public func files(key: String) -> [(key: String, file: MultipartFormDataFile)] {
        enumerated().flatMap { (i, element) in
            element.files(key: "\(key)[\(i)]")
        }
    }
}

nonisolated extension Dictionary: AnyMultipartFormDataFile where Key == String, Value == (any AnyMultipartFormDataFile)? {
    public func files(key: String) -> [(key: String, file: MultipartFormDataFile)] {
        flatMap { (elementKey, element) in
            element.files(key: "\(key)[\(elementKey)]")
        }
    }
}
