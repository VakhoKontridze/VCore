//
//  AlignedGridLayout.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 23.02.23.
//

import OSLog
public import SwiftUI

/// Vertical container that justifies collection of views with an alignment.
///
///     private let strings: [String] = [
///         "Monday", "Tuesday", "Wednesday",
///         "Thursday", "Friday", "Saturday",
///         "Sunday"
///     ]
///
///     var body: some View {
///         AlignedGridLayout(horizontalAlignment: .center, spacing: 5) {
///             ForEach(strings, id: \.self) { string in
///                 Text(string)
///                     .background(Color.accentColor.opacity(0.5))
///             }
///         }
///         .padding()
///     }
///
/// `AlignedGridLayout` also supports `VStack`/`HStack`.
/// `AlignedGridLayout` wraps content, so they can be placed in any stacked layout.
/// If content declared above is moved to `gridView(alignment:)` method, then they can be stacked.
///
///     var body: some View {
///         VStack {
///             gridView(alignment: .leading)
///             Divider()
///             gridView(alignment: .center)
///             Divider()
///             gridView(alignment: .trailing)
///         }
///     }
///
/// `AlignedGridLayout` also supports vertical `ScrollView` + `VStack`/`HStack`.
/// Layout will not break, since width can be calculated from the parent container, and height will wrap.
///
///     var body: some View {
///         ScrollView {
///             VStack {
///                 gridView(alignment: .leading)
///                 Divider()
///                 gridView(alignment: .center)
///                 Divider()
///                 gridView(alignment: .trailing)
///             }
///         }
///     }
///
/// `AlignedGridLayout` also supports horizontal `ScrollView` + `VStack`/`HStack`.
/// Without specifying an explicit width, layout will break, since width cannot be calculated from the parent container.
///
///     var body: some View {
///         ScrollView(.horizontal) {
///             HStack {
///                 gridView(alignment: .leading).frame(width: 300)
///                 Divider()
///                 gridView(alignment: .center).frame(width: 300)
///                 Divider()
///                 gridView(alignment: .trailing).frame(width: 300)
///             }
///         }
///     }
///
public struct AlignedGridLayout: Layout {
    // MARK: Properties
    private let horizontalAlignment: HorizontalAlignment
    private let verticalAlignment: VerticalAlignment

    private let spacingHorizontal: CGFloat
    private let spacingVertical: CGFloat

    // MARK: Initializers
    /// Initializes `AlignedGridLayout` with alignment and spacings.
    public init(
        horizontalAlignment: HorizontalAlignment,
        verticalAlignment: VerticalAlignment = .center,
        spacingHorizontal: CGFloat,
        spacingVertical: CGFloat
    ) {
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        self.spacingHorizontal = spacingHorizontal
        self.spacingVertical = spacingVertical
    }

    /// Initializes `AlignedGridLayout` with alignment and spacing.
    public init(
        horizontalAlignment: HorizontalAlignment,
        verticalAlignment: VerticalAlignment = .center,
        spacing: CGFloat
    ) {
        self.init(
            horizontalAlignment: horizontalAlignment,
            verticalAlignment: verticalAlignment,
            spacingHorizontal: spacing,
            spacingVertical: spacing
        )
    }

    // MARK: Layout
    public func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let width: CGFloat = proposal.width ?? 0

        let rects: [CGRect] = calculateRects(
            boundOrigin: .zero,
            boundWidth: width,
            subviews: subviews
        )

        let height: CGFloat = rects.last?.maxY ?? 0

        return CGSize(
            width: width,
            height: height
        )
    }

    public func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let rects: [CGRect] = calculateRects(
            boundOrigin: bounds.origin,
            boundWidth: bounds.size.width,
            subviews: subviews
        )

        for (subview, rect) in zip(subviews, rects) {
            subview.place(
                at: rect.origin,
                proposal: ProposedViewSize(rect.size)
            )
        }
    }

    // MARK: Helpers
    private func calculateRects(
        boundOrigin: CGPoint,
        boundWidth: CGFloat,
        subviews: Subviews
    ) -> [CGRect] {
        var rects: [[CGRect]] = [[]]

        // Positions subviews in a grid so that they fit horizontally.
        // If a row doesn't fit, it's moved to a new line.
        do {
            var gridRowIndex: Int = 0
            var origin: CGPoint = boundOrigin

            for subview in subviews {
                let size: CGSize = subview.sizeThatFits(.unspecified)

                let isOutOfBoundsHorizontally: Bool =
                    origin.x + spacingHorizontal + size.width >
                    boundOrigin.x + boundWidth

                if isOutOfBoundsHorizontally {
                    origin.x = boundOrigin.x

                    let biggestHeightInGridRow: CGFloat = {
                        let heights: [CGFloat] = rects[gridRowIndex].map { $0.size.height } // Unsafe

                        if let maxHeight: CGFloat = heights.max() {
                            return max(maxHeight, size.height)

                        } else {
                            return size.height
                        }
                    }()
                    origin.moveDown(withValue: biggestHeightInGridRow + spacingVertical)
                }

                let rect: CGRect = .init(origin: origin, size: size)

                if isOutOfBoundsHorizontally {
                    rects.append([rect])
                    gridRowIndex += 1

                } else {
                    rects[gridRowIndex].append(rect) // Unsafe
                }

                origin.moveRight(withValue: spacingHorizontal + size.width) // Prepares next row
            }
        }

        // Positions rows horizontally
        do {
            let remainingRowSpacings: [CGFloat] = rects.map { group in
                let subviewWidths: CGFloat = group.map { $0.width }.reduce(0, +)
                let spacingWidths: CGFloat = CGFloat(group.count-1) * spacingHorizontal
                let remainingSpacing: CGFloat = boundWidth - subviewWidths - spacingWidths

                return remainingSpacing
            }

            for i in rects.indices {
                for j in rects[i].indices {
                    let offset: CGFloat = {
                        switch horizontalAlignment {
                        case .leading: return 0
                        case .center: return remainingRowSpacings[i]/2 // Unsafe
                        case .trailing: return remainingRowSpacings[i] // Unsafe
                        default:
                            Logger.default.error("Unhandled 'HorizontalAlignment' '\(String(describing: horizontalAlignment))' in 'AlignedGridLayout'")
                            return remainingRowSpacings[i]/2 // Unsafe
                        }
                    }()

                    rects[i][j].origin.moveRight(withValue: offset)
                }
            }
        }

        // Positions rows vertically
        do {
            for i in rects.indices {
                guard let maxHeight: CGFloat = rects[i].max(by: \.size.height)?.size.height else {
                    continue
                }

                for j in rects[i].indices {
                    let offset: CGFloat = {
                        switch verticalAlignment {
                        case .top: return 0
                        case .center: return (maxHeight - rects[i][j].size.height)/2
                        case .bottom: return maxHeight - rects[i][j].size.height
                        default:
                            Logger.default.error("Unhandled 'VerticalAlignment' '\(String(describing: verticalAlignment))' in 'AlignedGridLayout'")
                            return (maxHeight - rects[i][j].size.height)/2
                        }
                    }()

                    rects[i][j].origin.moveDown(withValue: offset)
                }
            }
        }

        return rects.flatMap { $0 }
    }
}

#if DEBUG

#Preview("VStack") {
    VStack {
        GridSection(horizontalAlignment: .leading)
        Divider()
        GridSection(horizontalAlignment: .center)
        Divider()
        GridSection(horizontalAlignment: .trailing)
    }
}

#Preview("HStack") {
    HStack {
        GridSection(horizontalAlignment: .leading)
        Divider()
        GridSection(horizontalAlignment: .trailing)
    }
}

#Preview("Vertical Alignments") {
    VStack {
        GridSection(
            horizontalAlignment: .center,
            verticalAlignment: .top,
            hasDifferentHeights: true
        )
        Divider()
        GridSection(
            horizontalAlignment: .center,
            verticalAlignment: .center,
            hasDifferentHeights: true
        )
        Divider()
        GridSection(
            horizontalAlignment: .center,
            verticalAlignment: .bottom,
            hasDifferentHeights: true
        )
    }
}

#Preview("Vertical ScrollView & VStack") {
    ScrollView {
        VStack {
            GridSection(horizontalAlignment: .leading)
            Divider()
            GridSection(horizontalAlignment: .center)
            Divider()
            GridSection(horizontalAlignment: .trailing)
        }
    }
}

#Preview("Vertical ScrollView & HStack") {
    ScrollView {
        HStack {
            GridSection(horizontalAlignment: .leading)
            Divider()
            GridSection(horizontalAlignment: .trailing)
        }
    }
}

#Preview("Horizontal ScrollView & HStack") {
    ScrollView(.horizontal) {
        HStack {
            GridSection(horizontalAlignment: .leading).frame(width: 300)
            Divider()
            GridSection(horizontalAlignment: .center).frame(width: 300)
            Divider()
            GridSection(horizontalAlignment: .trailing).frame(width: 300)
        }
    }
}

private struct GridSection: View {
    // MARK: Properties - Parameters
    private let horizontalAlignment: HorizontalAlignment
    private let verticalAlignment: VerticalAlignment
    private let hasDifferentHeights: Bool

    // MARK: Properties - Data
    private let data: [String] = [
        "January", "February", "March",
        "April", "May", "June",
        "July", "August", "September",
        "October", "November", "December"
    ]

    // MARK: Initializers
    init(
        horizontalAlignment: HorizontalAlignment,
        verticalAlignment: VerticalAlignment = .center,
        hasDifferentHeights: Bool = false
    ) {
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        self.hasDifferentHeights = hasDifferentHeights
    }

    // MARK: Body
    var body: some View {
        AlignedGridLayout(
            horizontalAlignment: horizontalAlignment,
            verticalAlignment: verticalAlignment,
            spacing: 5
        ) {
            ForEach(data.enumeratedArray(), id: \.element) { (i, string) in
                Text(string)
                    .padding(3)
                    .padding(
                        .vertical,
                        hasDifferentHeights ? CGFloat(i % 3)*3 : 0
                    )

                    .background(Color.accentColor.opacity(0.5))

                    .clipShape(.rect(cornerRadius: 5))
            }
        }
        .padding()
    }
}

#endif
