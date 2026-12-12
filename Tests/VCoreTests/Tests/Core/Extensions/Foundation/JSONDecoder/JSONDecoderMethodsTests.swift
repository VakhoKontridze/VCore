//
//  JSONDecoderMethodsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct JSONDecoderMethodsTests {
    // MARK: Tests
    @Test
    func decodesDataToJSON() throws {
        let json: [String: Any] = ["key": "value"]
        let jsonData: Data = try JSONEncoder.encodeAnyToData(json)

        let output: [String: Any] = try JSONDecoder.decodeJSONFromData(jsonData)

        #expect(output["key"] as? String == json["key"] as? String)
    }

    @Test
    func decodesDataToJSONArray() throws {
        let json: [String: Any] = ["key": "value"]
        let jsonArray: [[String: Any]] = [json]
        let jsonArrayData: Data = try JSONEncoder.encodeAnyToData(jsonArray)

        let output: [[String: Any]] = try JSONDecoder.decodeJSONArrayFromData(jsonArrayData)
        let outputJSON: [String: Any] = try #require(output.first)

        #expect(outputJSON["key"] as? String == json["key"] as? String)
    }

    @Test
    func decodesJSONToObject() throws {
        let object: Object = .init(key: "value")
        let objectJSON: [String: Any] = try JSONEncoder().encodeObjectToJSON(object)

        let output: Object = try JSONDecoder().decodeObjectFromJSON(objectJSON)

        #expect(output.key == object.key)
    }

    @Test
    func decodesJSONArrayToObjects() throws {
        let objects: [Object] = [Object(key: "value1"), Object(key: "value2")]
        let objectsJSONArray: [[String: Any]] = try JSONEncoder().encodeObjectToJSONArray(objects)

        let output: [Object] = try JSONDecoder().decodeObjectFromJSONArray(objectsJSONArray)

        #expect(output.map { $0.key } == objects.map { $0.key })
    }

    // MARK: Types
    nonisolated private struct Object: Codable {
        let key: String?
    }
}
