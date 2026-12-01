//
//  Data+NonEmpty.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.09.23.
//

public import Foundation

nonisolated extension Data {
    /// Returns non-zero sized `Data`, or `nil`.
    ///
    ///     let data1: Data? = .init().nonEmpty // nil
    ///     let data2: Data? = .init("data".data(using: .utf8)!).nonEmpty // ...
    ///
    public var nonEmpty: Data? {
        if isEmpty {
            nil
        } else {
            self
        }
    }
}
