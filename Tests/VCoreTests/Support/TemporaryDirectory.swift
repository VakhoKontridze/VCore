//
//  TemporaryDirectory.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation

// Empty directory that is removed once the owner is gone
nonisolated final class TemporaryDirectory: Sendable {
    // MARK: Properties
    let url: URL

    // MARK: Initializers
    init() throws {
        self.url = FileManager.default.temporaryDirectory
            .appending(path: "VCoreTests-\(UUID().uuidString)", directoryHint: .isDirectory)

        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: url)
    }
}
