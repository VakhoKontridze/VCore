//
//  ModuleVersion.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 17.06.22.
//

import Foundation

/// Version according to the semantic versioning specification.
///
/// When initializing with `String`, valid formats are: `M`, `M.M`, and `M.M.P`.
/// Anything else, such as `1..2`, `.5`, or `1.`, returns `nil`.
///
///     ModuleVersion(string: Bundle.main.version)?.description // 1.0
///
nonisolated public struct ModuleVersion: Equatable, Hashable, Comparable, Identifiable, Sendable, CustomStringConvertible {
    // MARK: Properties
    /// Major version according to the semantic versioning standard.
    public var major: Int

    /// Minor version according to the semantic versioning standard.
    public var minor: Int

    /// Patch version according to the semantic versioning standard.
    public var patch: Int?

    /// Unwrapped patch version according to the semantic versioning standard.
    ///
    /// Contains `patch` or `0`.
    public var patchUnwrapped: Int { patch ?? 0 }

    private static let allowedCharacters: CharacterSet = .decimalDigits.union(CharacterSet(charactersIn: "."))

    // MARK: Initializers
    /// Initializes `ModuleVersion` with versions.
    public init(
        _ major: Int,
        _ minor: Int,
        _ patch: Int? = nil
    ) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    /// Initializes `ModuleVersion` with `String`.
    public init?(string: String?) {
        guard
            let string,
            string.contains(only: Self.allowedCharacters)
        else {
            return nil
        }

        let components: [String] = string.components(separatedBy: ".")
        let numbers: [Int] = components.compactMap { Int($0) }

        guard
            (1...3).contains(components.count),
            numbers.count == components.count // A component that isn't a number, or is empty, makes version malformed
        else {
            return nil
        }

        self.init(
            numbers[0], // Unsafe (checked above)
            numbers[safe: 1] ?? 0,
            numbers[safe: 2]
        )
    }

    // MARK: Equatable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        isEqual(
            lhs,
            to: rhs,
            by: \.major, \.minor, \.patchUnwrapped
        )
    }

    // MARK: Hashable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(major)
        hasher.combine(minor)
        hasher.combine(patchUnwrapped)
    }

    // MARK: Identifiable
    public var id: String { versionString() }

    // MARK: Comparable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        isLess(
            lhs,
            than: rhs,
            by: \.major, \.minor, \.patchUnwrapped
        )
    }

    // MARK: Custom String Convertible
    public var description: String { versionString() }

    // MARK: Formatting
    /// Version string.
    ///
    /// Patch of `0` is hidden, unless `showsPatch` is `true`.
    ///
    ///     ModuleVersion(1, 2, 0).versionString() // 1.2
    ///     ModuleVersion(1, 2, 0).versionString(showsPatch: true) // 1.2.0
    ///     ModuleVersion(1, 2, 3).versionString() // 1.2.3
    ///
    public func versionString(
        showsPatch: Bool = false
    ) -> String {
        if showsPatch || patchUnwrapped != 0 {
            "\(major).\(minor).\(patchUnwrapped)"
        } else {
            "\(major).\(minor)"
        }
    }
}
