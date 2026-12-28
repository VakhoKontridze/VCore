//
//  Data+SHA256HexString.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 28.12.26.
//

import CryptoKit
public import Foundation

nonisolated extension Data {
    /// SHA-256 digest as a lowercase hexadecimal `String` of 64 characters.
    ///
    ///     Data("abc".utf8).sha256HexString // ba7816bf...f20015ad
    ///
    public var sha256HexString: String {
        SHA256
            .hash(data: self)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
