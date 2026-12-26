//
//  UIImageInitWithUIColorTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

#if canImport(UIKit)

import Testing
import UIKit
@testable import VCore

nonisolated struct UIImageInitWithUIColorTests {
    // MARK: Tests
    @Test
    func keepsRequestedSizeOnAnyDisplayScale() throws {
        let size: CGSize = .init(width: 11, height: 7)

        let image: UIImage = try #require(UIImage(size: size, color: .red))

        #expect(image.size == size)
    }
}

#endif
