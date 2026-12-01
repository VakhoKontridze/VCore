//
//  TODO.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/10/21.
//

import Foundation
import OSLog

/// Logs message at `critical` level and calls `fatalError` because feature is not implemented.
///
///     func doSomething() {
///         TODO()
///     }
///
nonisolated public func TODO(
    _ message: String? = nil
) -> Never {
    if let message {
        Logger.default.critical("'TODO' not implemented: '\(message)'")
    } else {
        Logger.default.critical("'TODO' not implemented")
    }

    fatalError()
}
