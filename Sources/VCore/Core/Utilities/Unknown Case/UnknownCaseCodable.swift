//
//  UnknownCaseCodable.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

import Foundation

/// `UnknownCaseDecodable` type that is also `Encodable`, and throws `UnknownCaseEncodingError.unknownCase` when `unknown` is encoded,
/// so that a value this build doesn't know is never sent back.
///
///     nonisolated enum StatusDTO: String, UnknownCaseCodable {
///         case active
///         case archived
///         case unknown
///     }
///
nonisolated public protocol UnknownCaseCodable: UnknownCaseDecodable, Encodable where RawValue: Encodable & Equatable {}

nonisolated extension UnknownCaseCodable {
    public func encode(to encoder: any Encoder) throws {
        guard
            rawValue != Self.unknown.rawValue
        else {
            throw UnknownCaseEncodingError.unknownCase
        }

        var container: any SingleValueEncodingContainer = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
