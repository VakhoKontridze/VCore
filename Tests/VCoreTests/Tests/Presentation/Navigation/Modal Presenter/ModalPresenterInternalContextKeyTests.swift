//
//  ModalPresenterInternalContextKeyTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VCore

nonisolated struct ModalPresenterInternalContextKeyTests {
    // MARK: Tests
    @Test
    func usesRootKeyWithoutRootID() {
        #expect(ModalPresenterInternalContextKey(root: ModalPresenterRoot()).value == "root")
        #expect(ModalPresenterInternalContextKey(link: ModalPresenterLink(linkID: "a")).value == "root")
    }

    @Test
    func includesRootIDInKey() {
        #expect(ModalPresenterInternalContextKey(root: ModalPresenterRoot(rootID: "x")).value == "root-x")

        #expect(
            ModalPresenterInternalContextKey(
                link: ModalPresenterLink(
                    rootID: "x",
                    linkID: "a"
                )
            )
            .value == "root-x"
        )
    }
}
