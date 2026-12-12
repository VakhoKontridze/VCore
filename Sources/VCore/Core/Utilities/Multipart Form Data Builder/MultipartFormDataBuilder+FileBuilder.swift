//
//  MultipartFormDataBuilder+FileBuilder.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 11/20/21.
//

import Foundation

nonisolated extension MultipartFormDataBuilder {
    nonisolated struct FileBuilder {
        // MARK: Properties
        private let boundary: String

        private var lineBreak: String { MultipartFormDataBuilder.lineBreak }

        // MARK: Initializers
        init(boundary: String) {
            self.boundary = boundary
        }

        // MARK: Building
        func build(files: [String: (any AnyMultipartFormDataFile)?]) throws -> Data {
            var data: Data = .init()

            for (key, value) in files {
                for (fileKey, file) in value.files(key: key) {
                    try appendFile(key: fileKey, file: file, to: &data)
                }
            }

            return data
        }

        // MARK: Helpers
        private func appendFile(
            key: String,
            file: MultipartFormDataFile,
            to data: inout Data
        ) throws {
            guard let fileData: Data = file.data else { return }

            let filename: String = file.filename(key: key)

            try data.appendString("--\(boundary)\(lineBreak)")

            try data.appendString("Content-Disposition: form-data; name=\"\(key)\"; filename=\"\(filename)\"\(lineBreak)")
            try data.appendString("Content-Type: \(file.mimeType)\(lineBreak)\(lineBreak)")
            data.append(fileData)

            try data.appendString(lineBreak)
        }
    }
}
