//
//  ResultNoFailure.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 8/24/21.
//

import Foundation

/// Represents either Success or Failure, including an associated value in success case.
///
/// Can be used to represent a result type that has no associated Failure type to it.
/// For instance, a network request that doesn't return an error.
///
///     nonisolated struct UpdateUserDataGateway {
///         func fetch(
///             parameters: UpdateUserDataGatewayInput,
///             completion: (ResultNoFailure<UpdateUserGatewayOutput>) -> Void
///         )
///     }
///
nonisolated public enum ResultNoFailure<Success> {
    // MARK: Cases
    /// Success, storing a `Success` value.
    case success(Success)

    /// Failure.
    case failure

    // MARK: Initializers
    /// Initializes `ResultNoFailure` from a closure.
    public init(
        catching body: () throws -> Success
    ) {
        do {
            self = .success(try body())

        } catch {
            self = .failure
        }
    }

    // MARK: Transforms
    /// Returns a new result, mapping any success value using the given transformation.
    public func map<NewSuccess>(
        _ transform: (Success) -> NewSuccess
    ) -> ResultNoFailure<NewSuccess> {
        switch self {
        case .success(let success): .success(transform(success))
        case .failure: .failure
        }
    }

    /// Returns a new result, mapping any success value using the given
    /// transformation and unwrapping the produced result.
    public func flatMap<NewSuccess>(
        _ transform: (Success) -> ResultNoFailure<NewSuccess>
    ) -> ResultNoFailure<NewSuccess> {
        switch self {
        case .success(let success): transform(success)
        case .failure: .failure
        }
    }

    // MARK: Reading
    /// Returns the success value as a throwing expression.
    public func get() throws -> Success {
        switch self {
        case .success(let success):
            success

        case .failure:
            throw CastingError(
                from: "ResultNoFailure",
                to: String(describing: Success.self)
            )
        }
    }
}

nonisolated extension ResultNoFailure: Equatable where Success: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch lhs {
        case .success(let lhs):
            guard case .success(let rhs) = rhs else { return false }
            return lhs == rhs

        case .failure:
            guard case .failure = rhs else { return false }
            return true
        }
    }
}

nonisolated extension ResultNoFailure: Sendable where Success: Sendable {}
