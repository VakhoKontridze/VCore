//
//  PaddedUIView.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 20/5/26.
//

#if canImport(UIKit)

public import UIKit

/// Container that pads underlying `UIView`.
@available(watchOS, unavailable)
public final class PaddedUIView: UIView {
    // MARK: Properties - Appearance
    private var viewConstraintLeading: NSLayoutConstraint?
    private var viewConstraintTrailing: NSLayoutConstraint?
    private var viewConstraintTop: NSLayoutConstraint?
    private var viewConstraintBottom: NSLayoutConstraint?

    /// Leading margin.
    public var marginLeading: CGFloat {
        get { viewConstraintLeading?.constant ?? 0 }
        set { viewConstraintLeading?.constant = newValue }
    }

    /// Trailing margin.
    public var marginTrailing: CGFloat {
        get { (viewConstraintTrailing?.constant).map { -$0 } ?? 0 }
        set { viewConstraintTrailing?.constant = -newValue }
    }

    /// Top margin.
    public var marginTop: CGFloat {
        get { viewConstraintTop?.constant ?? 0 }
        set { viewConstraintTop?.constant = newValue }
    }

    /// Bottom margin.
    public var marginBottom: CGFloat {
        get { (viewConstraintBottom?.constant).map { -$0 } ?? 0 }
        set { viewConstraintBottom?.constant = -newValue }
    }

    // MARK: Properties - Subviews
    public let view: UIView

    // MARK: Initializers
    /// Initializes `PaddedUIView` with underlying view.
    public init(
        view: UIView
    ) {
        self.view = view
        super.init(frame: .zero)
        setUp()
    }

    /// Initializes `PaddedUIView` with underlying view and margins.
    public convenience init(
        leadingMargin: CGFloat,
        trailingMargin: CGFloat,
        topMargin: CGFloat,
        bottomMargin: CGFloat,
        view: UIView
    ) {
        self.init(view: view)

        setMargins(
            leading: leadingMargin,
            trailing: trailingMargin,
            top: topMargin,
            bottom: bottomMargin
        )
    }

    /// Initializes `PaddedUIView` with underlying view and margins.
    public convenience init(
        horizontalMargins: CGFloat,
        verticalMargins: CGFloat,
        view: UIView
    ) {
        self.init(view: view)

        setMargins(horizontal: horizontalMargins, vertical: verticalMargins)
    }

    /// Initializes `PaddedUIView` with underlying view and margins.
    public convenience init(
        margin: CGFloat,
        view: UIView
    ) {
        self.init(view: view)

        setMargins(margin: margin)
    }

    /// Initializes `PaddedUIView` with underlying view and margins.
    public convenience init(
        edgeInsets: UIEdgeInsets,
        view: UIView
    ) {
        self.init(view: view)

        setMargins(edgeInsets: edgeInsets)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: Setup
    private func setUp() {
        addSubviews()
        setUpConstraints()
    }

    private func addSubviews() {
        addSubview(view)
    }

    private func setUpConstraints() {
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: leadingAnchor)
                .storing(in: &viewConstraintLeading),
            view.trailingAnchor.constraint(equalTo: trailingAnchor)
                .storing(in: &viewConstraintTrailing),
            view.topAnchor.constraint(equalTo: topAnchor)
                .storing(in: &viewConstraintTop),
            view.bottomAnchor.constraint(equalTo: bottomAnchor)
                .storing(in: &viewConstraintBottom)
        ])
    }

    // MARK: Configuration
    /// Sets margins.
    public func setMargins(
        leading: CGFloat,
        trailing: CGFloat,
        top: CGFloat,
        bottom: CGFloat
    ) {
        marginLeading = leading
        marginTrailing = trailing
        marginTop = top
        marginBottom = bottom
    }

    /// Sets horizontal and vertical margins.
    public func setMargins(
        horizontal: CGFloat,
        vertical: CGFloat
    ) {
        marginLeading = horizontal
        marginTrailing = horizontal
        marginTop = vertical
        marginBottom = vertical
    }

    /// Sets margin.
    public func setMargins(
        margin: CGFloat
    ) {
        marginLeading = margin
        marginTrailing = margin
        marginTop = margin
        marginBottom = margin
    }

    /// Sets margins from `UIEdgeInsets`.
    public func setMargins(
        edgeInsets: UIEdgeInsets
    ) {
        marginLeading = edgeInsets.left
        marginTrailing = edgeInsets.right
        marginTop = edgeInsets.top
        marginBottom = edgeInsets.bottom
    }
}

#endif
