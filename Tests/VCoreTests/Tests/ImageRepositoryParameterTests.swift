//
//  ImageRepositoryParameterTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct ImageRepositoryParameterTests {
    // MARK: Tests - Disk Identifier
    @Test(arguments: Self.diskIdentifierRows)
    func buildsDiskIdentifier(
        parameter: ImageRepositoryParameter,
        expectedDiskIdentifier: String?
    ) {
        #expect(parameter.diskIdentifier == expectedDiskIdentifier)
    }

#if !os(watchOS)
    @Test
    func buildsDiskIdentifierOfPhoto() {
        let parameter: ImageRepositoryParameter = .photo(assetIdentifier: "identifier")

        #expect(parameter.diskIdentifier == "photo_assetid_identifier")
    }
#endif

    @Test
    func hasNoDiskIdentifierForImage() throws {
        let parameter: ImageRepositoryParameter = .image(image: try ImageFixtures.image(dimension: 10))

        #expect(parameter.diskIdentifier == nil)
    }

    @Test
    func buildsDiskIdentifierOfAssetFromGivenBundle() throws {
        let bundle: Bundle = .init(for: NSString.self)
        let bundleIdentifier: String = try #require(bundle.bundleIdentifier)

        let parameter: ImageRepositoryParameter = .asset(name: "logo", bundle: bundle)

        #expect(parameter.diskIdentifier == "asset_\(bundleIdentifier)_logo")
    }

    @Test
    func buildsDiskIdentifierOfAssetFromMainBundleByDefault() {
        let parameter: ImageRepositoryParameter = .asset(name: "logo")

        #expect(parameter.diskIdentifier == "asset_\(Bundle.main.bundleIdentifier ?? "main")_logo")
    }

    // MARK: Tests - Cache Cost
    @Test
    func costsPixelCountTimesFourForDataWithReadableHeader() throws {
        let parameter: ImageRepositoryParameter = .data(data: try ImageFixtures.pngData(width: 10, height: 6))

        #expect(parameter.cacheCost == 240)
    }

    @Test
    func costsByteCountForDataWithUnreadableHeader() {
        let parameter: ImageRepositoryParameter = .data(data: Data(count: 10))

        #expect(parameter.cacheCost == 10)
    }

    @Test
    func costsMoreForLargerImage() throws {
        let smallParameter: ImageRepositoryParameter = .image(image: try ImageFixtures.image(dimension: 10))
        let largeParameter: ImageRepositoryParameter = .image(image: try ImageFixtures.image(dimension: 20))

        #expect(smallParameter.cacheCost > 0)
        #expect(largeParameter.cacheCost > smallParameter.cacheCost)
    }

    // MARK: Fixtures
    nonisolated private static let diskIdentifierRows: [
        (
            parameter: ImageRepositoryParameter,
            expectedDiskIdentifier: String?
        )
    ] = [
        (
            parameter: .data(data: Data("abc".utf8)),
            expectedDiskIdentifier: "data_ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        ),
        (
            parameter: .local(url: #url("file:///images/image.jpg")),
            expectedDiskIdentifier: "local_file:///images/image.jpg"
        ),
        (
            parameter: .remote(url: #url("https://example.com/image.jpg?size=large")),
            expectedDiskIdentifier: "remote_https://example.com/image.jpg?size=large"
        )
    ]
}
