//
//  MultipartFormDataFileTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct MultipartFormDataFileTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                filename: nil as String?,
                mimeType: "",
                expectedFilename: "file"
            ),
            (
                filename: nil as String?,
                mimeType: "image/jpeg",
                expectedFilename: "file.jpeg"
            ),
            (
                filename: "small-image.jpg" as String?,
                mimeType: "",
                expectedFilename: "small-image.jpg"
            ),
            (
                filename: "small-image.jpg" as String?,
                mimeType: "image/jpeg",
                expectedFilename: "small-image.jpg"
            )
        ]
    )
    func derivesFilename(
        filename: String?,
        mimeType: String,
        expectedFilename: String
    ) {
        let file: MultipartFormDataFile = .init(
            filename: filename,
            mimeType: mimeType,
            data: Data()
        )

        #expect(file.filename(key: "file") == expectedFilename)
    }
}
