//
//  JSONEncoderMethodsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct JSONEncoderMethodsTests {
    // MARK: Tests
    @Test
    func encodesAnyToData() throws {
        let json: [String: Any] = ["key": "value"]
        let data: Data = try JSONEncoder.encodeAnyToData(json)

        let output: [String: Any] = try JSONDecoder.decodeJSONFromData(data)

        #expect(output["key"] as? String == "value")
    }

    @Test
    func encodesObjectToJSON() throws {
        let object: Object = .init(key: "value")
        let json: [String: Any] = try JSONEncoder().encodeObjectToJSON(object)

        let output: Object = try JSONDecoder().decodeObjectFromJSON(json)

        #expect(output.key == object.key)
    }

    @Test
    func encodesObjectsToJSONArray() throws {
        let objects: [Object] = [Object(key: "value1"), Object(key: "value2")]
        let jsonArray: [[String: Any]] = try JSONEncoder().encodeObjectToJSONArray(objects)

        let output: [Object] = try JSONDecoder().decodeObjectFromJSONArray(jsonArray)

        #expect(output.map { $0.key } == objects.map { $0.key })
    }

    // MARK: Types
    nonisolated private struct Object: Codable {
        let key: String?
    }
}
