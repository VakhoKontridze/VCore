//
//  UINavigationBarHeightTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

#if canImport(UIKit) && !os(watchOS)

import Testing
import UIKit
@testable import VCore

struct UINavigationBarHeightTests {
    // MARK: Tests
    @Test
    func hasPositiveHeight() {
        #expect(UINavigationBar.height > 0)
    }
}

#endif
