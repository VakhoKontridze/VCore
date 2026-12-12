//
//  MultipartFormDataBuilderTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.05.22.
//

import Foundation
import Testing
import VCore

nonisolated struct MultipartFormDataBuilderTests {
    // MARK: Tests - Build
    @Test
    func buildsOnlyClosingBoundaryForEmptyInput() throws {
        #expect(try Self.output() == Self.closingBoundary)
    }

    @Test
    func placesJSONBeforeFilesAndClosingBoundaryLast() throws {
        let output: String = try Self.output(
            json: ["key": "value"],
            files: ["file": Self.file(filename: "file.txt")]
        )

        let expectedOutput: String =
            Self.jsonPart(name: "key", value: "value") +
            Self.filePart(name: "file", filename: "file.txt") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func buildsFromEncodableObject() throws {
        let builder: MultipartFormDataBuilder = .init(boundary: Self.boundary)

        let (_, data): (String, Data) = try builder.build(object: Object(key: "value"), files: [:])

        let expectedOutput: String = Self.jsonPart(name: "key", value: "value") + Self.closingBoundary

        #expect(String(decoding: data, as: UTF8.self) == expectedOutput)
    }

    @Test
    func buildsFromJSONData() throws {
        let builder: MultipartFormDataBuilder = .init(boundary: Self.boundary)

        let (_, data): (String, Data) = try builder.build(
            data: Data(#"{"key": "value"}"#.utf8),
            files: [:]
        )

        let expectedOutput: String = Self.jsonPart(name: "key", value: "value") + Self.closingBoundary

        #expect(String(decoding: data, as: UTF8.self) == expectedOutput)
    }

    // MARK: Tests - JSON
    @Test(
        arguments: [
            (
                value: "text" as any Sendable,
                expectedText: "text"
            ),
            (
                value: true as any Sendable,
                expectedText: "true"
            ),
            (
                value: false as any Sendable,
                expectedText: "false"
            ),
            (
                value: 7 as any Sendable,
                expectedText: "7"
            ),
            (
                value: 1 as any Sendable,
                expectedText: "1"
            ),
            (
                value: 0 as any Sendable,
                expectedText: "0"
            ),
            (
                value: NSNumber(value: 1) as any Sendable,
                expectedText: "1"
            ),
            (
                value: NSNumber(value: 0) as any Sendable,
                expectedText: "0"
            ),
            (
                value: NSNumber(value: true) as any Sendable,
                expectedText: "true"
            ),
            (
                value: 1.5 as any Sendable,
                expectedText: "1.5"
            ),
            (
                value: Float(2.5) as any Sendable,
                expectedText: "2.5"
            )
        ]
    )
    func rendersValuesAsText(
        value: any Sendable,
        expectedText: String
    ) throws {
        let output: String = try Self.output(json: ["key": value])

        #expect(output == Self.jsonPart(name: "key", value: expectedText) + Self.closingBoundary)
    }

    @Test(
        arguments: [
            (valueJSON: "1", expectedText: "1"),
            (valueJSON: "0", expectedText: "0"),
            (valueJSON: "true", expectedText: "true"),
            (valueJSON: "false", expectedText: "false")
        ]
    )
    func rendersNumbersAndBooleansOfJSONDataApart(
        valueJSON: String,
        expectedText: String
    ) throws {
        let builder: MultipartFormDataBuilder = .init(boundary: Self.boundary)

        let (_, data): (String, Data) = try builder.build(
            data: Data("{\"key\": \(valueJSON)}".utf8),
            files: [:]
        )

        let expectedOutput: String = Self.jsonPart(name: "key", value: expectedText) + Self.closingBoundary

        #expect(String(decoding: data, as: UTF8.self) == expectedOutput)
    }

    @Test
    func rendersNestedDictionaryKeysInBrackets() throws {
        let innerJSON: [String: Any] = ["c": "value"]
        let outerJSON: [String: Any] = ["b": innerJSON]

        let output: String = try Self.output(json: ["a": outerJSON])

        #expect(output == Self.jsonPart(name: "a[b][c]", value: "value") + Self.closingBoundary)
    }

    @Test
    func rendersArrayKeysWithIndexes() throws {
        let output: String = try Self.output(json: ["a": ["first", "second"]])

        let expectedOutput: String =
            Self.jsonPart(name: "a[0]", value: "first") +
            Self.jsonPart(name: "a[1]", value: "second") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func rendersDictionariesInsideArray() throws {
        let output: String = try Self.output(json: ["a": [["b": "value"]]])

        #expect(output == Self.jsonPart(name: "a[0][b]", value: "value") + Self.closingBoundary)
    }

    @Test
    func rendersIndexPerLevelOfNestedArrays() throws {
        let output: String = try Self.output(json: ["a": [[1, 2], [3]]])

        let expectedOutput: String =
            Self.jsonPart(name: "a[0][0]", value: "1") +
            Self.jsonPart(name: "a[0][1]", value: "2") +
            Self.jsonPart(name: "a[1][0]", value: "3") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            "null",
            "[null]",
            "[[null]]",
            "[{\"b\": null}]",
            "{\"b\": null}",
            "{\"b\": {\"c\": null}}",
            "{\"b\": [null]}"
        ]
    )
    func leavesOutNullAtAnyDepth(valueJSON: String) throws {
        let builder: MultipartFormDataBuilder = .init(boundary: Self.boundary)

        let (_, data): (String, Data) = try builder.build(
            data: Data("{\"key\": \(valueJSON)}".utf8),
            files: [:]
        )

        #expect(String(decoding: data, as: UTF8.self) == Self.closingBoundary)
    }

    @Test
    func keepsIndexesOfArrayElementsAfterNull() throws {
        let output: String = try Self.output(json: ["a": ["first", NSNull(), "third"] as [Any]])

        let expectedOutput: String =
            Self.jsonPart(name: "a[0]", value: "first") +
            Self.jsonPart(name: "a[2]", value: "third") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            Int?.none as any Sendable,
            Int??.some(nil) as any Sendable,
            NSNull?.some(NSNull()) as any Sendable,
            [nil, nil] as [Int?] as any Sendable,
            [[nil]] as [[Int?]] as any Sendable,
            [Int?]?.some([nil]) as any Sendable,
            [["b": nil]] as [[String: Int?]] as any Sendable,
            ["b": nil] as [String: Int?] as any Sendable,
            ["b": ["c": nil]] as [String: [String: Int?]] as any Sendable,
            ["b": [nil]] as [String: [Int?]] as any Sendable
        ]
    )
    func leavesOutNilAtAnyDepth(value: any Sendable) throws {
        let output: String = try Self.output(json: ["key": value])

        #expect(output == Self.closingBoundary)
    }

    @Test
    func keepsIndexesOfArrayElementsAfterNil() throws {
        let output: String = try Self.output(json: ["a": ["first", nil, "third"] as [String?]])

        let expectedOutput: String =
            Self.jsonPart(name: "a[0]", value: "first") +
            Self.jsonPart(name: "a[2]", value: "third") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                value: Int?.some(5) as any Sendable,
                expectedText: "5"
            ),
            (
                value: Int??.some(5) as any Sendable,
                expectedText: "5"
            ),
            (
                value: Bool?.some(true) as any Sendable,
                expectedText: "true"
            ),
            (
                value: NSNumber?.some(1) as any Sendable,
                expectedText: "1"
            ),
            (
                value: Float?.some(2.5) as any Sendable,
                expectedText: "2.5"
            ),
            (
                value: String?.some("text") as any Sendable,
                expectedText: "text"
            ),
            (
                value: Decimal?.some(7) as any Sendable,
                expectedText: "7"
            ),
            (
                value: UInt64?.some(7) as any Sendable,
                expectedText: "7"
            )
        ]
    )
    func rendersValueOfOptionalAsText(
        value: any Sendable,
        expectedText: String
    ) throws {
        let output: String = try Self.output(json: ["key": value])

        #expect(output == Self.jsonPart(name: "key", value: expectedText) + Self.closingBoundary)
    }

    @Test
    func rendersElementsOfOptionalCollectionsUnderTheirOwnKeys() throws {
        let innerJSON: [String: [Decimal?]?] = ["b": [nil, 7]]

        let output: String = try Self.output(json: ["a": [String: [Decimal?]?]?.some(innerJSON) as Any])

        #expect(output == Self.jsonPart(name: "a[b][1]", value: "7") + Self.closingBoundary)
    }

    // MARK: Tests - Files
    @Test
    func rendersFilenameAndContentType() throws {
        let output: String = try Self.output(files: ["profile": Self.file(filename: "me.jpg")])

        let expectedOutput: String =
            Self.filePart(name: "profile", filename: "me.jpg") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func derivesFilenameFromKeyAndMimeType() throws {
        let output: String = try Self.output(files: ["profile": Self.file()])

        let expectedOutput: String =
            Self.filePart(name: "profile", filename: "profile.jpeg") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func skipsNilFileAndFileWithoutData() throws {
        let output: String = try Self.output(
            files: [
                "missing": nil,
                "empty": MultipartFormDataFile(mimeType: Self.mimeType, data: nil)
            ]
        )

        #expect(output == Self.closingBoundary)
    }

    @Test
    func rendersOnePartPerFileInArray() throws {
        let output: String = try Self.output(
            files: [
                "gallery": [
                    Self.file(filename: "IMG_0.jpg", content: "FIRST"),
                    Self.file(filename: "IMG_1.jpg", content: "SECOND")
                ]
            ]
        )

        let expectedOutput: String =
            Self.filePart(name: "gallery[0]", filename: "IMG_0.jpg", content: "FIRST") +
            Self.filePart(name: "gallery[1]", filename: "IMG_1.jpg", content: "SECOND") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func rendersFilesOfNestedDictionaryInBrackets() throws {
        let output: String = try Self.output(files: ["gallery": ["thumbnail": Self.file()]])

        let expectedOutput: String =
            Self.filePart(name: "gallery[thumbnail]", filename: "gallery[thumbnail].jpeg") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func rendersFilesOfArrayInsideNestedDictionary() throws {
        let output: String = try Self.output(
            files: [
                "gallery": [
                    "images": [
                        nil,
                        Self.file(filename: "IMG_1.jpg")
                    ]
                ]
            ]
        )

        let expectedOutput: String =
            Self.filePart(name: "gallery[images][1]", filename: "IMG_1.jpg") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    @Test
    func rendersFilesOfCustomType() throws {
        let output: String = try Self.output(
            files: [
                "avatar": Avatar(),
                "gallery": nil
            ]
        )

        let expectedOutput: String =
            Self.filePart(name: "avatar[large]", filename: "avatar[large].jpeg", content: "LARGE") +
            Self.filePart(name: "avatar[small]", filename: "avatar[small].jpeg", content: "SMALL") +
            Self.closingBoundary

        #expect(output == expectedOutput)
    }

    // MARK: Helpers
    private static func output(
        json: [String: Any] = [:],
        files: [String: (any AnyMultipartFormDataFile)?] = [:]
    ) throws -> String {
        let builder: MultipartFormDataBuilder = .init(boundary: boundary)

        let (_, data): (String, Data) = try builder.build(json: json, files: files)

        return String(decoding: data, as: UTF8.self)
    }

    // MARK: Fixtures
    private static let boundary: String = "BOUNDARY"

    private static let mimeType: String = "image/jpeg"

    private static let closingBoundary: String = "--BOUNDARY--\r\n"

    private static func file(
        filename: String? = nil,
        content: String = "DATA"
    ) -> MultipartFormDataFile {
        .init(
            filename: filename,
            mimeType: mimeType,
            data: Data(content.utf8)
        )
    }

    private static func jsonPart(name: String, value: String) -> String {
        "--BOUNDARY\r\nContent-Disposition: form-data; name=\"\(name)\"\r\n\r\n\(value)\r\n"
    }

    private static func filePart(
        name: String,
        filename: String,
        content: String = "DATA"
    ) -> String {
        let disposition: String = "Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\""

        return "--BOUNDARY\r\n\(disposition)\r\nContent-Type: \(mimeType)\r\n\r\n\(content)\r\n"
    }

    // MARK: Types
    @CodingKeysGeneration
    nonisolated private struct Object: Encodable {
        @CKGProperty let key: String
    }

    nonisolated private struct Avatar: AnyMultipartFormDataFile {
        func files(key: String) -> [(key: String, file: MultipartFormDataFile)] {
            [
                ("\(key)[large]", MultipartFormDataBuilderTests.file(content: "LARGE")),
                ("\(key)[small]", MultipartFormDataBuilderTests.file(content: "SMALL"))
            ]
        }
    }
}
