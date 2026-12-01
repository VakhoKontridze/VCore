//
//  Numeric+NonZero.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 26.11.23.
//

import Foundation

nonisolated extension Numeric {
    /// Returns non-zero sized `Numeric`, or `nil`.
    ///
    ///     let number1: Int? = 0.nonZero // nil
    ///     let number2: Int? = 1.nonZero // 1
    ///
    public var nonZero: Self? {
        if self == 0 {
            nil
        } else {
            self
        }
    }
}
