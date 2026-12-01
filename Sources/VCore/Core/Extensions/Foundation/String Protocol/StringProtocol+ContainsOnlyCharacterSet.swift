//
//  StringProtocol+ContainsOnlyCharacterSet.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 17.06.22.
//

public import Foundation

nonisolated extension StringProtocol {
    /// Returns `Bool` indicating if `String` only contains given `CharacterSet`.
    ///
    ///     let phoneNumber: String = "0123456789"
    ///     let flag: Bool = phoneNumber.contains(only: .decimalDigits) // true
    ///
    public func contains(
        only characterSet: CharacterSet
    ) -> Bool {
        !contains { char in
            char.unicodeScalars.allSatisfy { unicodeScalar in
                !characterSet.contains(unicodeScalar)
            }
        }
    }
}

nonisolated extension StringProtocol {
    /// Returns `Bool` indicating if `String` only contains given `CharacterSet`.
    ///
    ///     let phoneNumber: String = "+0123456789"
    ///     let flag: Bool = phoneNumber.contains(only: [.decimalDigits, .symbols]) // true
    ///
    public func contains(
        only characterSets: [CharacterSet]
    ) -> Bool {
        contains(only: characterSets.unified)
    }
}
