//
//  UnknownCaseRepresentable.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

import Foundation

/// Domain `enum` with a case for a value this build doesn't know, which pickers never offer.
///
///     nonisolated enum Source: UnknownCaseRepresentable {
///         case manual
///         case marketplace
///         case unknown
///     }
///
///     Picker("Source", selection: $source) {
///         ForEach(Source.knownCases, id: \.self) { ... }
///     }
///
nonisolated public protocol UnknownCaseRepresentable: CaseIterable, Equatable {
    /// Case for a value this build doesn't know.
    static var unknown: Self { get }
}

nonisolated extension UnknownCaseRepresentable {
    /// Indicates if value is `unknown`.
    public var isUnknown: Bool {
        self == .unknown
    }

    /// All cases, except `unknown`.
    public static var knownCases: [Self] {
        allCases.filter { !$0.isUnknown }
    }
}
