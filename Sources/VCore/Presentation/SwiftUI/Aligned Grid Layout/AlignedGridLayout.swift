//
//  AlignedGridLayout.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 23.02.23.
//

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
/// A subview that's wider than the layout is proposed the layout's width, so its text wraps or truncates.
/// It takes up a row of its own, however narrow its wrapped text is.
/// A subview that ignores the proposal, such as one with a fixed size, overflows the layout.
/// If the layout has no width, as in a horizontal `ScrollView`, subviews aren't limited.
///
///     var body: some View {
///         AlignedGridLayout(horizontalAlignment: .leading, spacing: 5) {
///             Text("Lorem ipsum dolor sit amet")
///             Text("Lorem ipsum dolor sit amet").lineLimit(1)
///             Text("Lorem ipsum dolor sit amet").fixedSize()
///         }
///         .frame(width: 100)
///     }
///
nonisolated public struct AlignedGridLayout: Layout {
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

        return CGSize(
            width: width,
            height: geometry.height(
                containerWidth: width,
                items: items(proposal: proposal, subviews: subviews)
            )
        )
    }

    public func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let items: [AlignedGridLayoutItem] = items(proposal: proposal, subviews: subviews)

        let rects: [CGRect] = geometry.rects(
            containerWidth: bounds.size.width,
            items: items
        )

        for (subview, (item, rect)) in zip(subviews, zip(items, rects)) {
            subview.place(
                at: CGPoint(
                    x: bounds.origin.x + rect.origin.x,
                    y: bounds.origin.y + rect.origin.y
                ),
                proposal: item.proposal
            )
        }
    }

    // MARK: Helpers
    private var geometry: AlignedGridLayoutGeometry {
        .init(
            horizontalAlignment: horizontalAlignment,
            verticalAlignment: verticalAlignment,
            spacingHorizontal: spacingHorizontal,
            spacingVertical: spacingVertical
        )
    }

    // Capped by the proposal in both passes, so that measuring and placing give a subview the same size
    private func items(proposal: ProposedViewSize, subviews: Subviews) -> [AlignedGridLayoutItem] {
        subviews.map { subview in
            AlignedGridLayoutItem(
                maxWidth: proposal.width,
                measure: { subview.sizeThatFits($0) }
            )
        }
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

#Preview("Wide Subview") {
    VStack {
        GridSection(
            horizontalAlignment: .leading,
            hasWideSubview: true
        )
        Divider()
        GridSection(
            horizontalAlignment: .center,
            hasWideSubview: true
        )
        Divider()
        GridSection(
            horizontalAlignment: .trailing,
            hasWideSubview: true
        )
    }
    .frame(width: 300)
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
            GridSection(horizontalAlignment: .leading)
                .frame(width: 300)
            Divider()
            GridSection(horizontalAlignment: .center)
                .frame(width: 300)
            Divider()
            GridSection(horizontalAlignment: .trailing)
                .frame(width: 300)
        }
    }
}

private struct GridSection: View {
    // MARK: Properties - Parameters
    private let horizontalAlignment: HorizontalAlignment
    private let verticalAlignment: VerticalAlignment
    private let hasDifferentHeights: Bool
    private let hasWideSubview: Bool

    // MARK: Properties - Data
    private var data: [String] {
        if hasWideSubview {
            [
                "January",
                "February, March, April, May, June, July, August, September, October, and November",
                "December"
            ]

        } else {
            [
                "January", "February", "March",
                "April", "May", "June",
                "July", "August", "September",
                "October", "November", "December"
            ]
        }
    }

    // MARK: Initializers
    init(
        horizontalAlignment: HorizontalAlignment,
        verticalAlignment: VerticalAlignment = .center,
        hasDifferentHeights: Bool = false,
        hasWideSubview: Bool = false
    ) {
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        self.hasDifferentHeights = hasDifferentHeights
        self.hasWideSubview = hasWideSubview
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
