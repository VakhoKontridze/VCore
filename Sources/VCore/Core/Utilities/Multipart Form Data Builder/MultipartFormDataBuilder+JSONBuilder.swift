//
//  MultipartFormDataBuilder+JSONBuilder.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/20/21.
//

import Foundation

nonisolated extension MultipartFormDataBuilder {
    nonisolated struct JSONBuilder {
        // MARK: Properties
        private let boundary: String

        private var lineBreak: String { MultipartFormDataBuilder.lineBreak }

        // MARK: Initializers
        init(boundary: String) {
            self.boundary = boundary
        }

        // MARK: Building
        func build(json: [String: Any]) throws -> Data {
            var data: Data = .init()

            for (key, value) in json {
                try appendValue(key: key, value: value, to: &data)
            }

            return data
        }

        // MARK: Helpers
        private func appendValue(
            key: String,
            value: Any,
            to data: inout Data
        ) throws {
            guard let value: Any = unwrappedValue(value) else { return } // `nil` isn't sent, as a form has no such value

            switch value {
            case let array as [Any]:
                for (i, element) in array.enumerated() {
                    try appendValue(key: "\(key)[\(i)]", value: element, to: &data)
                }

            case let json as [String: Any]:
                for (elementKey, element) in json {
                    try appendValue(key: "\(key)[\(elementKey)]", value: element, to: &data)
                }

            case is NSNull:
                break // JSON `null` isn't sent either

            default:
                try data.appendString("--\(boundary)\(lineBreak)")
                try data.appendString("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak)\(lineBreak)")
                try data.appendString("\(text(value: value))\(lineBreak)")
            }
        }

        // `Any` hides an `Optional`, which would be sent as its description
        private func unwrappedValue(_ value: Any) -> Any? {
            guard let optional: any OptionalProtocol = value as? any OptionalProtocol else {
                return value
            }

            return optional.wrappedValue.flatMap { unwrappedValue($0) }
        }

        private func text(value: Any) -> String {
            switch value {
            case let bool as Bool where isBoolean(value: value): bool ? "true" : "false"
            case let string as String: string
            case let int as Int: String(int)
            case let double as Double: String(double)
            case let float as Float: String(float)
            default: String(describing: value)
            }
        }

        // `NSNumber` casts to `Bool` when it's 1 or 0, so only its Core Foundation type tells the two apart
        private func isBoolean(value: Any) -> Bool {
            guard let number: NSNumber = value as? NSNumber else { return false }

            return CFGetTypeID(number) == CFBooleanGetTypeID()
        }
    }
}

nonisolated private protocol OptionalProtocol {
    var wrappedValue: Any? { get }
}

nonisolated extension Optional: OptionalProtocol {
    fileprivate var wrappedValue: Any? { self }
}
