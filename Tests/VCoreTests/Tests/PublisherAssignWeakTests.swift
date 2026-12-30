//
//  PublisherAssignWeakTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 21.02.24.
//

import Combine
import Foundation
@testable import VCore
import XCTest

// XCTest stays, as the leak check needs `addTeardownBlock`
nonisolated final class PublisherAssignWeakTests: XCTestCase {
    // MARK: Tests
    func testDoesNotRetainObject() {
        let model: Model = .init()
        assertInstanceIsDeallocated(model)
    }

    // MARK: Types
    nonisolated private final class Model: @unchecked Sendable {
        // MARK: Properties
        var value: Int {
            get { queue.sync { _value } }
            set { queue.sync(flags: .barrier) { _value = newValue } }
        }
        private var _value: Int = 0

        private let publisher: PassthroughSubject<Int, Never> = .init()

        // Not a lock, as `assignWeak(to:on:)` only needs a property that any thread may set
        private let queue: DispatchQueue = .init(
            label: "com.vakhtang-kontridze.vcore.publisher-assign-weak-tests-model",
            attributes: .concurrent
        )

        private var cancellables: Set<AnyCancellable> = []

        // MARK: Initializers
        init() {
            addSubscriptions()
        }

        // MARK: Subscriptions
        private func addSubscriptions() {
            publisher
                .assignWeak(to: \.value, on: self)
                .store(in: &cancellables)
        }
    }
}
