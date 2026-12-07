//
//  DataState.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 14/6/26.
//

import Foundation
import OSLog

/// State of a value that is fetched.
///
/// A store or a model fills it through `fetchDataState(object:state:task:isRefresh:fetch:)`,
/// a `View` starts the load through `View.autoLoad(_:isEnabled:perform:)`,
/// and a `View`'s body consumes it through an exhaustive `switch`.
///
///     @Observable
///     final class UserStore {
///         private(set) var currentUserState: DataState<User, any Error> = .idle
///         ...
///     }
///
///     var body: some View {
///         ZStack {
///             switch userStore.currentUserState {
///             case .idle:
///                 EmptyView()
///
///             case .loading:
///                 ProgressView()
///
///             case .success(let currentUser):
///                 Text(currentUser.name)
///
///             case .failure(let error):
///                 Text(error.localizedDescription)
///             }
///         }
///         .autoLoad(userStore.currentUserState, perform: fetchCurrentUser)
///     }
///
@CaseNameGeneration
nonisolated public enum DataState<Success, Failure> {
    // MARK: Cases
    /// Value isn't requested yet.
    case idle

    /// Value is being fetched.
    case loading

    /// Value is fetched.
    case success(Success)

    /// Value failed to fetch.
    case failure(Failure)

    // MARK: Properties
    /// Fetched value, if present.
    public var success: Success? {
        if case .success(let success) = self {
            success
        } else {
            nil
        }
    }

    private var successOrError: Success {
        get throws {
            guard case .success(let value) = self else { throw NoSuccessError() }
            return value
        }
    }

    // MARK: Mutating
    /// Mutates fetched value in place, if present, and returns the result of the transform.
    ///
    ///     projectsState.mutate { projects in
    ///         projects.removeAll { $0.id == deletedProjectID }
    ///     }
    ///
    @discardableResult
    public mutating func mutate<Transformed>(
        _ transform: (inout Success) -> Transformed
    ) -> Transformed? {
        guard case .success(var value) = self else {
            return nil
        }

        let transformed: Transformed = transform(&value)
        self = .success(value)

        return transformed
    }

    // MARK: Aggregating
    /// Aggregates several `DataState`s into one.
    ///
    /// Result is `failure` if any input failed, `loading` if any is loading, `idle` if any is idle,
    /// and otherwise `success` with a tuple of every value.
    ///
    ///     let state: DataState = .aggregate(
    ///         subscriptionStore.subscriptionState,
    ///         projectStore.currentProjectState
    ///     )
    ///
    public static func aggregate<each S>(_ states: repeat DataState<each S, any Error>) -> Self
        where
            Success == (repeat each S),
            Failure == AggregateError
    {
        var errors: [any Error] = []
        for state in repeat each states {
            if case .failure(let error) = state {
                errors.append(error)
            }
        }

        if !errors.isEmpty {
            return .failure(AggregateError(errors))
        }

        for state in repeat each states {
            if case .loading = state {
                return .loading
            }
        }

        for state in repeat each states {
            if case .idle = state {
                return .idle
            }
        }

        do {
            return .success((repeat try (each states).successOrError))

        } catch {
            Logger.default.fault("Failed to aggregate states past their failures in 'DataState': \(String(reflecting: error))")
            return .loading
        }
    }

    // MARK: Types
    nonisolated private struct NoSuccessError: BaseErrorProtocol {
        static var domain: String { "com.vakhtang-kontridze.vcore.data-state" }
        let code: Int = 1
        var description: String { "Data isn't loaded" }
    }
}

nonisolated extension DataState: Equatable where Success: Equatable, Failure: Equatable {}

nonisolated extension DataState: Hashable where Success: Hashable, Failure: Hashable {}

nonisolated extension DataState: Sendable where Success: Sendable, Failure: Sendable {}
