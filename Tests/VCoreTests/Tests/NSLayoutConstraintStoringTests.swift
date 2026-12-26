//
//  NSLayoutConstraintStoringTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 09.05.22.
//

#if canImport(UIKit) && !os(watchOS)

import Testing
import UIKit
@testable import VCore

struct NSLayoutConstraintStoringTests {
    // MARK: Tests
    @Test
    func storesConstraintInVariable() {
        let view: UIView = .init()

        var constraint: NSLayoutConstraint?
        NSLayoutConstraint.activate([
            view.widthAnchor.constraint(equalToConstant: 100)
                .storing(in: &constraint)
        ])

        #expect(constraint?.constant == 100)
    }
}

#endif
