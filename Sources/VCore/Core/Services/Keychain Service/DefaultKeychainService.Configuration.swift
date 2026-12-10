//
//  KeychainServiceConfiguration.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11.11.22.
//

public import Foundation

nonisolated extension DefaultKeychainService {
    /// Configuration.
    ///
    /// Can be used to customize queries:
    ///
    ///     let configuration: KeychainServiceConfiguration = .init(
    ///         getQuery: GetQuery(query: [
    ///             kSecClass as String: kSecClassGenericPassword,
    ///             kSecAttrSynchronizable as String: kCFBooleanTrue as Any,
    ///             kSecReturnData as String: kCFBooleanTrue as Any,
    ///             kSecMatchLimit as String: kSecMatchLimitOne
    ///         ]),
    ///         setQuery: ...,
    ///         deleteQuery: ...
    ///     )
    ///
    ///     let keychainService: KeychainService = .init(configuration: configuration)
    ///
    ///     let data: Data? = keychainService.get(key: "key")
    ///
    @MemberwiseInitializable(comment: "/// Initializes `Configuration`.")
    nonisolated public struct Configuration {
        // MARK: Properties
        /// Get query.
        public var getQuery: GetQuery

        /// Set query.
        public var setQuery: SetQuery

        /// Delete query.
        public var deleteQuery: DeleteQuery

        // MARK: Initializers
        /// Default value.
        public static var `default`: Self {
            .init(
                getQuery: .default,
                setQuery: .default,
                deleteQuery: .default
            )
        }

        // MARK: Types
        /// Get query.
        ///
        /// Declared query shouldn't contain `kSecAttrAccount`, since it is passed in `build(key:)` method.
        @MemberwiseInitializable(comment: "/// Initializes `GetQuery` with query.")
        nonisolated public struct GetQuery {
            // MARK: Properties
            /// Query.
            public var query: [String: Any]

            /// Default query.
            public static var defaultQuery: [String: Any] {
                [
                    kSecClass as String: kSecClassGenericPassword,
                    kSecAttrSynchronizable as String: kCFBooleanTrue as Any,
                    kSecReturnData as String: kCFBooleanTrue as Any,
                    kSecMatchLimit as String: kSecMatchLimitOne
                ]
            }

            // MARK: Initializers
            /// Default value.
            public static var `default`: Self {
                .init(query: defaultQuery)
            }

            // MARK: Building
            /// Builds query with key.
            public func build(key: String) -> [String: Any] {
                var query = query
                query[kSecAttrAccount as String] = key
                return query
            }
        }

        /// Set query.
        ///
        /// Declared query shouldn't contain `kSecAttrAccount` and `kSecValueData`, since they are passed in `build(key:data:)` method.
        @MemberwiseInitializable(comment: "/// Initializes `SetQuery` with query.")
        nonisolated public struct SetQuery {
            // MARK: Properties
            /// Query.
            public var query: [String: Any]

            /// Default query.
            public static var defaultQuery: [String: Any] {
                [
                    kSecClass as String: kSecClassGenericPassword as String,
                    kSecAttrSynchronizable as String: kCFBooleanTrue as Any
                ]
            }

            // MARK: Initializers
            /// Default value.
            public static var `default`: Self {
                .init(query: defaultQuery)
            }

            // MARK: Building
            /// Builds query with key and data.
            public func build(key: String, value: Data) -> [String: Any] {
                var query = query
                query[kSecAttrAccount as String] = key
                query[kSecValueData as String] = value
                return query
            }
        }

        /// Delete query.
        ///
        /// Declared query shouldn't contain `kSecAttrAccount`, since it is passed in `build(key:)` method.
        @MemberwiseInitializable(comment: "/// Initializes `DeleteQuery` with query.")
        nonisolated public struct DeleteQuery {
            // MARK: Properties
            /// Query.
            public var query: [String: Any]

            /// Default query.
            public static var defaultQuery: [String: Any] {
                [
                    kSecClass as String: kSecClassGenericPassword as String,
                    kSecAttrSynchronizable as String: kCFBooleanTrue as Any
                ]
            }

            // MARK: Initializers
            /// Default value.
            public static var `default`: Self {
                .init(query: defaultQuery)
            }

            // MARK: Building
            /// Builds query with key.
            public func build(key: String) -> [String: Any] {
                var query = query
                query[kSecAttrAccount as String] = key
                return query
            }
        }
    }
}
