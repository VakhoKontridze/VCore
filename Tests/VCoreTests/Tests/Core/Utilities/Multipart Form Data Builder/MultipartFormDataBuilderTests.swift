//
//  MultipartFormDataBuilderTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.05.22.
//

// No need to cover `NSImage`

import SwiftUI
import Testing
@testable import VCore

@Suite(
    .enabled(if: DefaultNetworkReachabilityService.shared.status?.isConnected == true),
    .timeLimit(.minutes(1))
)
nonisolated struct MultipartFormDataBuilderTests {
    // MARK: Properties
    private let imagePrefix: String = "data:image/jpeg;base64,"

    // MARK: Tests
    @Test
    func test() async throws {
#if canImport(UIKit)

        let profileImage: UIImage? = .init(
            size: CGSize(dimension: 100),
            color: .red
        )

        let galleryImages: [UIImage?]? = [
            UIImage(size: CGSize(dimension: 100), color: .green),
            UIImage(size: CGSize(dimension: 100), color: .blue)
        ]

#endif

        let jsonObject: JSONPart = .init(key: "value")

#if canImport(UIKit)
        let files: [String: (any AnyMultipartFormDataFile)?] = [
            "profile": MultipartFormDataFile(
                mimeType: "image/jpeg",
                data: profileImage?.jpegData(compressionQuality: 0.25)
            ),

            "gallery": galleryImages?.enumerated().compactMap { (index, image) in
                MultipartFormDataFile(
                    filename: "IMG_\(index).jpg",
                    mimeType: "image/jpeg",
                    data: image?.jpegData(compressionQuality: 0.25)
                )
            }
        ]
#else
        let files: [String: (any AnyMultipartFormDataFile)?] = [:]
#endif

        let (boundary, httpData): (String, Data) = try MultipartFormDataBuilder().build(
            object: jsonObject,
            files: files
        )

        var request: URLRequest = .init(url: #url("https://httpbin.org/post"))
        request.httpMethod = "POST"

        try request.addHTTPHeaderFields(
            object: MultipartFormDataAuthorizedRequestHeaderFields(
                boundary: boundary,
                token: "token"
            )
        )

        request.httpBody = httpData.nonEmpty

        let (data, response): (Data, URLResponse) = try await URLSession.shared.data(for: request)
        guard response.isSuccessHTTPStatusCode else { return }

        let result: [String: Any] = try JSONDecoder.decodeJSONFromData(data)

        #expect(
            (result["form"] as? [String: Any])?["key"] as? String ==
            "value"
        )

#if canImport(UIKit)

        let firstGalleryImage: UIImage? = try #require(galleryImages?[safe: 0])
        let secondGalleryImage: UIImage? = try #require(galleryImages?[safe: 1])

        #expect(
            ((result["files"] as? [String: Any])?["profile"] as? String)?.replacingOccurrences(of: imagePrefix, with: "") ==
            profileImage?.jpegData(compressionQuality: 0.25)?.base64EncodedString()
        )

        #expect(
            ((result["files"] as? [String: Any])?["gallery[0]"] as? String)?.replacingOccurrences(of: imagePrefix, with: "") ==
            firstGalleryImage?.jpegData(compressionQuality: 0.25)?.base64EncodedString()
        )

        #expect(
            ((result["files"] as? [String: Any])?["gallery[1]"] as? String)?.replacingOccurrences(of: imagePrefix, with: "") ==
            secondGalleryImage?.jpegData(compressionQuality: 0.25)?.base64EncodedString()
        )

#endif
    }

    // MARK: Types
    @CodingKeysGeneration
    nonisolated private struct JSONPart: Encodable {
        @CKGProperty let key: String
    }
}
