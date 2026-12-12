//
//  SessionManagerTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 17.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct SessionManagerTests {
    // MARK: Tests
    @Test
    func startsFromInitialID() async {
        let sessionManager: SessionManager = .init(initialID: 5)

        let currentID: Int = await sessionManager.currentID
        let id: Int = await sessionManager.generateNewID()

        #expect(currentID == 5)
        #expect(id == 6)
    }

    @Test
    func validatesLatestGeneratedID() async {
        let sessionManager: SessionManager = .init()

        let id: Int = await sessionManager.generateNewID()
        let currentID: Int = await sessionManager.currentID
        let isValid: Bool = await sessionManager.isValidID(id)

        #expect(currentID == id)
        #expect(isValid)
    }

    @Test
    func invalidatesIDAfterNewOneIsGenerated() async {
        let sessionManager: SessionManager = .init()

        let id: Int = await sessionManager.generateNewID()
        _ = await sessionManager.generateNewID()
        let isValid: Bool = await sessionManager.isValidID(id)

        #expect(!isValid)
    }
}
