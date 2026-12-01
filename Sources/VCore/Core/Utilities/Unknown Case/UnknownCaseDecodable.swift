//
//  UnknownCaseDecodable.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

import Foundation
import OSLog

/// `Decodable` `RawRepresentable` type that decodes a raw value it doesn't know as `unknown`, instead of throwing.
///
/// Unknown value is logged as an error, followed by an `assertionFailure()`,
/// which is skipped while `ProcessInfo.isTestsRun` is `true`, so that tests can feed unknown values on purpose.
///
///     nonisolated enum SourceDTO: String, UnknownCaseDecodable {
///         case manual
///         case marketplace
///         case unknown
///     }
///
nonisolated public protocol UnknownCaseDecodable: Decodable where Self: RawRepresentable {
    /// Type that raw value is decoded as.
    associatedtype DecodeType: Decodable where DecodeType == RawValue

    /// Case that unknown raw value is decoded as.
    static var unknown: Self { get }

    /// Raw value.
    var rawValue: DecodeType { get }
}

nonisolated extension UnknownCaseDecodable {
    public init(from decoder: any Decoder) throws {
        let container: any SingleValueDecodingContainer = try decoder.singleValueContainer()
        let rawValue: DecodeType = try container.decode(DecodeType.self)

        guard
            let aCase: Self = .init(rawValue: rawValue)
        else {
            Logger.default.error("Unknown case '\(String(describing: rawValue))' in '\(Self.self)'")
            if !ProcessInfo.processInfo.isTestsRun { assertionFailure() }
            self = .unknown
            return
        }

        self = aCase
    }
}
