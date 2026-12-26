//
//  MessageError.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
@testable import VCore

// Error whose description is the message it's built with
nonisolated struct MessageError: BaseErrorProtocol {
    // MARK: Properties
    static let domain: String = "com.vakhtang-kontridze.vcore.tests.message"
    let code: Int = 1
    let description: String

    // MARK: Initializers
    init(_ description: String = "Message") {
        self.description = description
    }
}
