//
//  AggregateError.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 15/6/26.
//

import Foundation

/// Error that combines several errors, such as the failures of `DataState.aggregate(_:)`.
///
/// Description joins descriptions of every error into one paragraph,
/// and returns description of a single error as it is.
nonisolated public struct AggregateError: BaseErrorProtocol {
    // MARK: Properties
    public static let domain: String = "com.vakhtang-kontridze.vcore.aggregate"
    public let code: Int = 1
    public let description: String

    // MARK: Initializers
    /// Initializes `AggregateError` with errors.
    public init(
        _ errors: [any Error]
    ) {
        self.description = errors
            .map { $0.localizedDescription }
            .joinedAsParagraph()
    }

    // MARK: Equatable
    public static func == (lhs: Self, rhs: Self) -> Bool { // Every aggregate shares one code
        lhs.description == rhs.description
    }
}

nonisolated extension [String] {
    fileprivate func joinedAsParagraph() -> String {
        let elements: [String] = self
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard elements.count > 1 else { // One sentence takes no trailing period
            return elements.first ?? ""
        }

        return elements
            .map { element in
                if
                    let last: Character = element.last,
                    ".!?".contains(last)
                {
                    element

                } else {
                    element + "."
                }
            }
            .joined(separator: " ")
    }
}
