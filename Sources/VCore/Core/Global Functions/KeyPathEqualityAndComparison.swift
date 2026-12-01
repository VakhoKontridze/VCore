//
//  KeyPathEqualityAndComparison.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 18.06.22.
//

import Foundation

/// Returns a `Bool` value indicating whether the value of the first argument is equal to that of the second argument with given `KeyPath`s.
///
///     isEqual(
///         objectA,
///         to: objectB,
///         by: \.a, \.b
///     )
///
nonisolated public func isEqual<T, each Property>(
    _ lhs: T,
    to rhs: T,
    by keyPaths: repeat KeyPath<T, each Property>
) -> Bool
    where repeat each Property: Equatable
{
    for keyPath in repeat each keyPaths {
        guard lhs[keyPath: keyPath] == rhs[keyPath: keyPath] else {
            return false
        }
    }

    return true
}

/// Returns a `Bool` value indicating whether the value of the first argument is less than that of the second argument with given `KeyPath`s.
///
///     isLess(
///         objectA,
///         than: objectB,
///         by: \.a, \.b
///     )
///
nonisolated public func isLess<T, each Property>(
    _ lhs: T,
    than rhs: T,
    by keyPaths: repeat KeyPath<T, each Property>
) -> Bool
    where repeat each Property: Comparable
{
    for keyPath in repeat each keyPaths {
        let lhs = lhs[keyPath: keyPath]
        let rhs = rhs[keyPath: keyPath]

        if lhs != rhs {
            return lhs < rhs
        }
    }

    return false
}

/// Returns a `Bool` value indicating whether the value of the first argument is less than or equal to that of the second argument with given `KeyPath`s.
///
///     isLessThanOrEqual(
///         objectA,
///         to: objectB,
///         by: \.a, \.b
///     )
///
nonisolated public func isLessThanOrEqual<T, each Property>(
    _ lhs: T,
    to rhs: T,
    by keyPaths: repeat KeyPath<T, each Property>
) -> Bool
    where repeat each Property: Comparable
{
    !isLess(
        rhs,
        than: lhs,
        by: repeat each keyPaths
    )
}

/// Returns a `Bool` value indicating whether the value of the first argument is greater than that of the second argument with given `KeyPath`s.
///
///     isGreater(
///         objectA,
///         than: objectB,
///         by: \.a, \.b
///     )
///
nonisolated public func isGreater<T, each Property>(
    _ lhs: T,
    than rhs: T,
    by keyPaths: repeat KeyPath<T, each Property>
) -> Bool
    where repeat each Property: Comparable
{
    isLess(
        rhs,
        than: lhs,
        by: repeat each keyPaths
    )
}

/// Returns a `Bool` value indicating whether the value of the first argument is greater than or equal to that of the second argument with given `KeyPath`s.
///
///     isGreaterThanOrEqual(
///         objectA,
///         to: objectB,
///         by: \.a, \.b
///     )
///
nonisolated public func isGreaterThanOrEqual<T, each Property>(
    _ lhs: T,
    to rhs: T,
    by keyPaths: repeat KeyPath<T, each Property>
) -> Bool
    where repeat each Property: Comparable
{
    !isLess(
        lhs,
        than: rhs,
        by: repeat each keyPaths
    )
}
