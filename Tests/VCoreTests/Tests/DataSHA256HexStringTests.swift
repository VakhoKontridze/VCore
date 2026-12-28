//
//  DataSHA256HexStringTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 28.12.26.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct DataSHA256HexStringTests {
    // MARK: Tests
    @Test(
        arguments: [
            (input: "", expectedOutput: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"),
            (input: "abc", expectedOutput: "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
            (input: "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq", expectedOutput: "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1")
        ]
    )
    func hashesToHexadecimal(input: String, expectedOutput: String) {
        #expect(Data(input.utf8).sha256HexString == expectedOutput)
    }
}
