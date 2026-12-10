//
//  AuthorizedRequestHeaderFields.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 10.12.26.
//

import Foundation

/// Authorized request header fields that pass `authorization` as `Bearer \(token)`.
///
/// Can be used in `URLRequest` whose body isn't JSON, such as a media download.
///
///     var request: URLRequest = ...
///     try request.addHTTPHeaderFields(
///         object: AuthorizedRequestHeaderFields(
///             token: "token"
///         )
///     )
///
@CodingKeysGeneration
nonisolated public struct AuthorizedRequestHeaderFields: Sendable, Encodable {
    // MARK: Properties
    /// Authorization.
    @CKGProperty("Authorization") public let authorization: String

    // MARK: Initializers
    /// Initializes `AuthorizedRequestHeaderFields` with token.
    public init(token: String) {
        self.authorization = "Bearer \(token)"
    }
}
