//
//  FIXME.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 31.12.23.
//

import Foundation
import OSLog

/// Logs message at `critical` level and calls `fatalError` because feature is not implemented.
///
///     func doSomething() {
///         FIXME()
///     }
///
nonisolated public func FIXME(
    _ message: String? = nil
) -> Never {
    if let message {
        Logger.default.critical("'FIXME' not implemented: '\(message)'")
    } else {
        Logger.default.critical("'FIXME' not implemented")
    }

    fatalError()
}
