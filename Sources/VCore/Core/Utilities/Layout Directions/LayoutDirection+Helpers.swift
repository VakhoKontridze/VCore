//
//  LayoutDirection.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 27.02.23.
//

import OSLog
public import SwiftUI

nonisolated extension LayoutDirection {
    // MARK: Properties
    /// Indicates if layout direction is reversed.
    public var isReversed: Bool {
        switch self {
        case .leftToRight: return false
        case .rightToLeft: return true
        @unknown default:
            Logger.default.fault("Unhandled 'LayoutDirection' '\(String(describing: self))' in 'LayoutDirection.isReversed'")
            return false
        }
    }

    // MARK: Transforms
    /// Returns reversed dimension.
    public func reversed() -> Self {
        switch self {
        case .leftToRight: return .rightToLeft
        case .rightToLeft: return .leftToRight
        @unknown default:
            Logger.default.fault("Unhandled 'LayoutDirection' '\(String(describing: self))' in 'LayoutDirection.reversed()'")
            return .rightToLeft
        }
    }

    // MARK: Mapping
    /// Converts `LayoutDirection` to `Alignment`.
    public var toAlignment: Alignment {
        switch self {
        case .leftToRight: return .leading
        case .rightToLeft: return .trailing
        @unknown default:
            Logger.default.fault("Unhandled 'LayoutDirection' '\(String(describing: self))' in 'LayoutDirection.toAlignment'")
            return .leading
        }
    }

    /// Converts `LayoutDirection` to `Edge`.
    public var toEdge: Edge {
        switch self {
        case .leftToRight: return .leading
        case .rightToLeft: return .trailing
        @unknown default:
            Logger.default.fault("Unhandled 'LayoutDirection' '\(String(describing: self))' in 'LayoutDirection.toEdge'")
            return .leading
        }
    }

    /// Converts `LayoutDirection` to `Edge.Set`.
    public var toEdgeSet: Edge.Set {
        switch self {
        case .leftToRight: return .leading
        case .rightToLeft: return .trailing
        @unknown default:
            Logger.default.fault("Unhandled 'LayoutDirection' '\(String(describing: self))' in 'LayoutDirection.toEdgeSet'")
            return .leading
        }
    }
}
