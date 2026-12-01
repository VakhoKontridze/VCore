//
//  JSONDecoderMethodsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 15.05.22.
//

import Foundation
import Testing
@testable import VCore

@Suite
nonisolated struct JSONDecoderMethodsTests {
    // MARK: Tests
    @Test
    func testDataToJSON() throws {
        let json: [String: Any] = ["key": "value"]
        let jsonData: Data = try JSONEncoder.encodeAnyToData(json)

        let json2: [String: Any] = try JSONDecoder.decodeJSONFromData(jsonData)

        #expect(json2["key"] as? String == json["key"] as? String)
    }

    @Test
    func testDataToJSONArray() throws {
        let json: [String: Any] = ["key": "value"]
        let jsonArray: [[String: Any]] = [json]
        let jsonArrayData: Data = try JSONEncoder.encodeAnyToData(jsonArray)

        let jsonArray2: [[String: Any]] = try JSONDecoder.decodeJSONArrayFromData(jsonArrayData)
        let json2: [String: Any] = try #require(jsonArray2.first)

        #expect(json2["key"] as? String == json["key"] as? String)
    }

    @Test
    func testJSONToObject() throws {
        let object: Object = .init(key: "value")
        let objectJSON: [String: Any] = try JSONEncoder().encodeObjectToJSON(object)

        let objects2: Object = try JSONDecoder().decodeObjectFromJSON(objectJSON)

        #expect(objects2.key == object.key)
    }

    @Test
    func testJSONArrayToObjects() throws {
        let objects: [Object] = [Object(key: "value1"), Object(key: "value2")]
        let objectsJSONArray: [[String: Any]] = try JSONEncoder().encodeObjectToJSONArray(objects)

        let objects2: [Object] = try JSONDecoder().decodeObjectFromJSONArray(objectsJSONArray)

        #expect(objects2.map { $0.key } == objects.map { $0.key })
    }

    // MARK: Types
    nonisolated private struct Object: Codable {
        let key: String?
    }
}
