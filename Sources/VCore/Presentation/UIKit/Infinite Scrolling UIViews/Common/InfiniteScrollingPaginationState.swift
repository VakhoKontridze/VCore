//
//  InfiniteScrollingPaginationState.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/10/21.
//

#if canImport(UIKit) && !os(watchOS)

import Foundation

/// Enumeration that represents state.
nonisolated public enum InfiniteScrollingPaginationState: Sendable, CaseIterable {
    // MARK: Cases
    /// Indicates that `UIActivityIndicator` is visible and additional pagination cannot occur.
    case loading

    /// Indicates that pagination can occur.
    case canPaginate

    /// Indicates that pagination cannot occur.
    case cannotPaginate

    // MARK: Properties
    var isLoading: Bool {
        if case .loading = self {
            true
        } else {
            false
        }
    }

    var isCanPaginate: Bool {
        if case .canPaginate = self {
            true
        } else {
            false
        }
    }
}

#endif
