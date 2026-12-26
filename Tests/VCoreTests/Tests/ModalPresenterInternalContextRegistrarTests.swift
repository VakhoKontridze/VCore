//
//  ModalPresenterInternalContextRegistrarTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VCore

struct ModalPresenterInternalContextRegistrarTests {
    // MARK: Tests
    @Test
    func resolvesSameContextForSameKey() {
        let registrar: ModalPresenterInternalContextRegistrar = .shared

        let rootKey: ModalPresenterInternalContextKey = .init(root: ModalPresenterRoot(rootID: "registrar-same"))
        let linkKey: ModalPresenterInternalContextKey = .init(
            link: ModalPresenterLink(
                rootID: "registrar-same",
                linkID: "a"
            )
        )

        #expect(registrar.resolve(key: rootKey) === registrar.resolve(key: rootKey))
        #expect(registrar.resolve(key: rootKey) === registrar.resolve(key: linkKey))
    }

    @Test
    func resolvesDifferentContextsForDifferentKeys() {
        let registrar: ModalPresenterInternalContextRegistrar = .shared

        let firstKey: ModalPresenterInternalContextKey = .init(root: ModalPresenterRoot(rootID: "registrar-first"))
        let secondKey: ModalPresenterInternalContextKey = .init(root: ModalPresenterRoot(rootID: "registrar-second"))

        #expect(registrar.resolve(key: firstKey) !== registrar.resolve(key: secondKey))
    }
}
