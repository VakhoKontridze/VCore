//
//  DataStateLoad.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/12/26.
//

import Foundation

/// Load that shows `loading` until it ends, as reported by `DataStateLoadTracker`.
nonisolated public struct DataStateLoad: Hashable, Identifiable, Sendable {
    // MARK: Properties
    /// ID, unique within the process.
    public let id: UInt64

    /// `#fileID` of the code that started the load.
    public let fileID: String

    /// `#function` of the code that started the load.
    public let function: String

    // MARK: Types
    /// Result of a load.
    nonisolated public enum Result: Hashable, Sendable {
        /// Load succeeded.
        case success

        /// Load failed.
        case failure

        /// Load was cancelled, or superseded by a newer one.
        case cancellation
    }
}
