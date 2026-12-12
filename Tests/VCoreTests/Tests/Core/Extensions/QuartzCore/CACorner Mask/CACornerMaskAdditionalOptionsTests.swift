//
//  CACornerMaskAdditionalOptionsTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 13.06.22.
//

#if canImport(QuartzCore) && !os(watchOS)

import QuartzCore
import Testing
@testable import VCore

nonisolated struct CACornerMaskAdditionalOptionsTests {
    // MARK: Tests
    @Test
    func combinesOppositeEdgeCornersIntoAllCorners() {
        #expect(CACornerMask.layerMinXCorners.union(.layerMaxXCorners) == .layerAllCorners)
        #expect(CACornerMask.layerMinYCorners.union(.layerMaxYCorners) == .layerAllCorners)
    }
}

#endif
