//
//  ProcessInfo+IsTestsRun.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 25/10/26.
//

public import Foundation

nonisolated extension ProcessInfo {
    /// Indicates if process is running for tests.
    ///
    /// Set by the test host for both `XCTest` and `Swift Testing`.
    ///
    ///     let isTestsRun: Bool = ProcessInfo.processInfo.isTestsRun
    ///
    public var isTestsRun: Bool {
        environment["XCTestConfigurationFilePath"] != nil
    }
}
