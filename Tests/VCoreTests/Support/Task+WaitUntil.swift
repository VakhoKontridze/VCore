//
//  Task+WaitUntil.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
@testable import VCore

nonisolated extension Task where Success == Never, Failure == Never {
    // Polls for a state that a task started by the subject reaches, until a 10-second deadline
    static func waitUntil(_ condition: () -> Bool) async throws {
        let deadline: ContinuousClock.Instant = .now + .seconds(10)

        while ContinuousClock.now < deadline {
            if condition() { return }
            await Task.yield()
        }

        throw WaitUntilTimeoutError()
    }
}

nonisolated struct WaitUntilTimeoutError: BaseErrorProtocol {
    static let domain: String = "com.vakhtang-kontridze.vcore.tests.wait-until-timeout"
    let code: Int = 1
    var description: String { "The condition never held" }
}
