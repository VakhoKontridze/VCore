//
//  AlignedGridLayoutItem.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 13.12.26.
//

import SwiftUI

nonisolated struct AlignedGridLayoutItem {
    // MARK: Properties
    let size: CGSize
    let proposal: ProposedViewSize
    let isCapped: Bool

    // MARK: Initializers
    init(
        maxWidth: CGFloat?, // If `nil`, infinite, or not positive, item isn't capped
        measure: (ProposedViewSize) -> CGSize
    ) {
        let idealSize: CGSize = measure(.unspecified)

        if
            let maxWidth,
            maxWidth > 0, // A layout with no proposed width is placed `0` wide, which would hide every item
            idealSize.width > maxWidth + AlignedGridLayoutGeometry.fitTolerance
        {
            let proposal: ProposedViewSize = .init(
                width: maxWidth,
                height: nil
            )

            self.size = measure(proposal)
            self.proposal = proposal
            self.isCapped = true

        } else {
            self.size = idealSize
            self.proposal = ProposedViewSize(idealSize)
            self.isCapped = false
        }
    }
}
