//
//  ResultNoSuccess.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 08.06.22.
//

import Foundation

/// Represents either Success or Failure, including an associated value in failure case.
///
/// Can be used to represent a result type that has no associated Success type to it.
/// For instance, a network request that doesn't return an object.
///
///     nonisolated struct UpdateUserDataGateway {
///         func fetch(
///             parameters: UpdateUserDataParameters,
///             completion: (ResultNoSuccess<any Error>) -> Void
///         )
///     }
///
nonisolated public enum ResultNoSuccess<Failure> where Failure: Error {
    // MARK: Cases
    /// Success.
    case success

    /// Failure, storing a `Failure` value.
    case failure(Failure)

    // MARK: Initializers
    /// Initializes `ResultNoSuccess` from a closure.
    public init(
        catching body: () throws(Failure) -> Void
    ) {
        do {
            try body()
            self = .success

        } catch {
            self = .failure(error)
        }
    }

    // MARK: Transforms
    /// Returns a new result, mapping any failure value using the given transformation.
    public func mapError<NewFailure>(
        _ transform: (Failure) -> NewFailure
    ) -> ResultNoSuccess<NewFailure>
        where NewFailure: Error
    {
        switch self {
        case .success: .success
        case .failure(let failure): .failure(transform(failure))
        }
    }

    /// Returns a new result, mapping any failure value using the given
    /// transformation and unwrapping the produced result.
    public func flatMapError<NewFailure>(
        _ transform: (Failure) -> ResultNoSuccess<NewFailure>
    ) -> ResultNoSuccess<NewFailure>
        where NewFailure: Error
    {
        switch self {
        case .success: .success
        case .failure(let failure): transform(failure)
        }
    }
}

nonisolated extension ResultNoSuccess: Equatable where Failure: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch lhs {
        case .success:
            guard case .success = rhs else { return false }
            return true

        case .failure(let lhs):
            guard case .failure(let rhs) = rhs else { return false }
            return lhs == rhs
        }
    }
}

nonisolated extension ResultNoSuccess: Sendable where Failure: Sendable {}
