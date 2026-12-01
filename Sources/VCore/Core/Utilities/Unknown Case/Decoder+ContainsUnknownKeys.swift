//
//  Decoder+ContainsUnknownKeys.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/11/26.
//

import Foundation
import OSLog

nonisolated extension Decoder {
    /// Indicates if keyed container holds keys outside `knownKeys`, such as ones a newer server added to an object this build writes back,
    /// which its synthesized encoding would drop.
    ///
    /// Unknown keys are logged as an error, followed by an `assertionFailure()`,
    /// which is skipped while `ProcessInfo.isTestsRun` is `true`.
    /// The caller marks the value unknown, so that it's never written.
    ///
    ///     init(from decoder: any Decoder) throws {
    ///         ...
    ///
    ///         self.holdsUnknownField = try decoder.containsUnknownKeys(
    ///             knownKeys: Set(CodingKeys.allCases.map { $0.stringValue }),
    ///             type: Self.self
    ///         )
    ///     }
    ///
    public func containsUnknownKeys(
        knownKeys: Set<String>,
        type: Any.Type
    ) throws -> Bool {
        let container: KeyedDecodingContainer = try container(keyedBy: AnyCodingKey.self)

        let unknownKeys: [String] = container
            .allKeys
            .map { $0.stringValue }
            .filter { !knownKeys.contains($0) }
            .sorted()

        guard !unknownKeys.isEmpty else { return false }

        Logger.default.error("Unknown keys '\(unknownKeys.joined(separator: ", "))' in '\(type)'")
        if !ProcessInfo.processInfo.isTestsRun { assertionFailure() }

        return true
    }
}

nonisolated private struct AnyCodingKey: CodingKey {
    // MARK: Properties
    let stringValue: String
    let intValue: Int?

    // MARK: Initializers
    init(stringValue: String) {
        self.stringValue = stringValue
        self.intValue = nil
    }

    init?(intValue: Int) {
        self.stringValue = String(intValue)
        self.intValue = intValue
    }
}
