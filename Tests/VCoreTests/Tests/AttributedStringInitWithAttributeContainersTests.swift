//
//  AttributedStringInitWithAttributeContainersTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 07.02.24.
//

import SwiftUI
import Testing
@testable import VCore

nonisolated struct AttributedStringInitWithAttributeContainersTests {
    // MARK: Tests - Valid
    @Test
    func keepsPlainStringAsOneComponent() {
        let output: [Component] = Self.components(of: "Lorem ipsum", tagNames: [])

        #expect(output == [Component(nil, "Lorem ipsum")])
    }

    @Test
    func splitsStringAroundSingleTag() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum</a> dolor", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", "ipsum"),
                Component(nil, " dolor")
            ]
        )
    }

    @Test
    func splitsStringAroundMultipleTags() {
        let output: [Component] = Self.components(
            of: "Lorem <a>ipsum dolor</a> sit amet, <b>consectetur adipiscing</b> elit",
            tagNames: ["a", "b"]
        )

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", "ipsum dolor"),
                Component(nil, " sit amet, "),
                Component("b", "consectetur adipiscing"),
                Component(nil, " elit")
            ]
        )
    }

    @Test
    func splitsStringStartingWithTag() {
        let output: [Component] = Self.components(of: "<a>Lorem</a> ipsum dolor", tagNames: ["a"])

        #expect(
            output == [
                Component("a", "Lorem"),
                Component(nil, " ipsum dolor")
            ]
        )
    }

    @Test
    func splitsStringEndingWithTag() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum</a>", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", "ipsum")
            ]
        )
    }

    @Test
    func keepsLessThanSignInsideTag() {
        let output: [Component] = Self.components(of: "Lorem <a><</a>", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", "<")
            ]
        )
    }

    @Test
    func keepsGreaterThanSignInsideTag() {
        let output: [Component] = Self.components(of: "Lorem <a>></a>", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", ">")
            ]
        )
    }

    @Test
    func keepsSlashInsideTag() {
        let output: [Component] = Self.components(of: "Lorem <a>/</a>", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", "/")
            ]
        )
    }

    // MARK: Tests - Invalid
    @Test
    func doesNotSupportNestedTags() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum <b>dolor</b> sit</a> amet", tagNames: ["a", "b"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component("a", "ipsum <b>dolor</b> sit"),
                Component(nil, " amet")
            ]
        )
    }

    @Test
    func treatsOpeningTagWithoutClosingBracketAsText() {
        let output: [Component] = Self.components(of: "Lorem <a", tagNames: ["a"])

        #expect(output == [Component(nil, "Lorem <a")])
    }

    @Test
    func treatsOpeningTagWithTextBeforeClosingBracketAsText() {
        let output: [Component] = Self.components(of: "Lorem <a ipsum</a> dolor", tagNames: ["a"])

        #expect(output == [Component(nil, "Lorem <a ipsum</a> dolor")])
    }

    @Test
    func treatsSlashInOpeningTagAsText() {
        let output: [Component] = Self.components(of: "Lorem </a>ipsum</a> dolor", tagNames: ["a"])

        #expect(output == [Component(nil, "Lorem </a>ipsum</a> dolor")])
    }

    @Test
    func treatsOpeningTagWithoutNameAsText() {
        let output: [Component] = Self.components(of: "Lorem <> ipsum</a> dolor", tagNames: ["a"])

        #expect(output == [Component(nil, "Lorem <> ipsum</a> dolor")])
    }

    @Test
    func treatsClosingTagWithoutClosingBracketAsText() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum</a", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component(nil, "ipsum</a")
            ]
        )
    }

    @Test
    func treatsClosingTagWithTextBeforeClosingBracketAsText() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum</a dolor", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component(nil, "ipsum</a dolor")
            ]
        )
    }

    @Test
    func keepsStrayClosingBracketBeforeTag() {
        let output: [Component] = Self.components(of: "> Lorem <a>ipsum</a> dolor", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "> Lorem "),
                Component("a", "ipsum"),
                Component(nil, " dolor")
            ]
        )
    }

    @Test
    func treatsClosingTagWithoutSlashAsText() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum<a> dolor", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component(nil, "ipsum<a> dolor")
            ]
        )
    }

    @Test
    func treatsClosingTagWithoutNameAsText() {
        let output: [Component] = Self.components(of: "Lorem <a>ipsum</> dolor", tagNames: ["a"])

        #expect(
            output == [
                Component(nil, "Lorem "),
                Component(nil, "ipsum</> dolor")
            ]
        )
    }

    // MARK: Helpers
    private static func components(
        of string: String,
        tagNames: [Character]
    ) -> [Component] {
        string
            .components(separatedByTagNames: tagNames)
            .map { Component($0.tagName, $0.substring) }
    }

    // MARK: Types
    nonisolated private struct Component: Equatable {
        let tagName: Character?
        let substring: String

        init(_ tagName: Character?, _ substring: String) {
            self.tagName = tagName
            self.substring = substring
        }
    }
}
