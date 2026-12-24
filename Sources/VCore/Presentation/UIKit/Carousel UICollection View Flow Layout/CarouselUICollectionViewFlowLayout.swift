//
//  CarouselUICollectionViewFlowLayout.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 18.08.22.
//

#if canImport(UIKit) && !os(watchOS)

import OSLog
public import UIKit

/// Layout object that organizes items into a grid with a flowing carousel alignment.
///
/// Item size should be set via `itemSize` property.
/// Alternately, `CarouselUICollectionViewFlowLayoutItemSize` can be passed as a parameter in `init`,
/// which only takes item `height`, and horizontal `inset`, and dynamically resizes the `UICollectionViewCell`.
///
/// Spacing can be set via `minimumLineSpacing` property.
/// Alternately, `spacing` can be passed as a parameter in `init`.
///
///     lazy var collectionView: UICollectionView = {
///         let layout: CarouselUICollectionViewFlowLayout = .init(
///             itemSize: CarouselUICollectionViewFlowLayoutItemSize(inset: 40, height: nil),
///             spacing: 20
///         )
///
///         let collectionView: UICollectionView = .init(
///             frame: .zero,
///             collectionViewLayout: layout
///         )
///
///         collectionView.translatesAutoresizingMaskIntoConstraints = false
///
///         collectionView.showsHorizontalScrollIndicator = false
///         collectionView.isPagingEnabled = false
///
///         collectionView.delegate = self
///         collectionView.dataSource = self
///
///         collectionView.register(
///             UICollectionViewCell.self,
///             forCellWithReuseIdentifier: String(describing: UICollectionViewCell.self)
///         )
///
///         return collectionView
///     }()
///
///     view.addSubview(collectionView)
///
///     NSLayoutConstraint.activate([
///         collectionView.heightAnchor.constraint(equalToConstant: 100),
///         collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
///         collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
///         collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
///     ])
///
open class CarouselUICollectionViewFlowLayout: UICollectionViewFlowLayout {
    // MARK: Properties
    private let carouselItemSize: CarouselUICollectionViewFlowLayoutItemSize?
    private let spacing: CGFloat?

    // MARK: Initializers
    /// Initializes `CarouselUICollectionViewFlowLayout`.
    public init(
        itemSize carouselItemSize: CarouselUICollectionViewFlowLayoutItemSize? = nil,
        spacing: CGFloat? = nil
    ) {
        self.carouselItemSize = carouselItemSize
        self.spacing = spacing

        super.init()

        scrollDirection = .horizontal
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: Lifecycle
    override open func prepare() {
        super.prepare()
        setUp()
    }

    // MARK: Setup
    private func setUp() {
        guard let collectionView else {
            Logger.default.fault("'CarouselUICollectionViewFlowLayout' isn't attached to a 'UICollectionView'")
            return
        }

        guard isValid(collectionView: collectionView) else {
            return // Logged internally
        }

        carouselItemSize.map { itemSize = $0.size(containerSize: collectionView.bounds.size) }

        spacing.map { minimumLineSpacing = $0 }

        let inset: CGFloat = {
            if let carouselItemSize {
                carouselItemSize.inset
            } else {
                (collectionView.bounds.size.width - itemSize.width) / 2
            }
        }()

        sectionInset = UIEdgeInsets(
            top: 0,
            left: inset,
            bottom: 0,
            right: inset
        )

        collectionView.decelerationRate = .fast
    }

    // MARK: Collection View Layout
    override open var flipsHorizontallyInOppositeLayoutDirection: Bool { true }

    override open func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        newBounds.size != collectionView?.bounds.size
    }

    override open func targetContentOffset(
        forProposedContentOffset proposedContentOffset: CGPoint,
        withScrollingVelocity velocity: CGPoint
    ) -> CGPoint {
        guard
            let collectionView,
            let targetContentOffsetX: CGFloat = targetContentOffsetX(
                collectionView: collectionView,
                proposedContentOffsetX: proposedContentOffset.x,
                velocityX: velocity.x
            )
        else {
            return super.targetContentOffset(
                forProposedContentOffset: proposedContentOffset,
                withScrollingVelocity: velocity
            )
        }

        return CGPoint(
            x: targetContentOffsetX,
            y: proposedContentOffset.y
        )
    }

    private func targetContentOffsetX(
        collectionView: UICollectionView,
        proposedContentOffsetX: CGFloat,
        velocityX: CGFloat
    ) -> CGFloat? {
        let bounds: CGRect = collectionView.bounds

        // Finger has just lifted, so its translation still leads back to where the drag began
        let translationX: CGFloat = collectionView.panGestureRecognizer.translation(in: collectionView).x
        let initialBounds: CGRect = bounds.offsetBy(dx: translationX, dy: 0)

        // Reaches past the visible items, as the one that a flick moves to may still be outside of bounds
        let adjacentItemReach: CGFloat =
            itemSize.width +
            minimumLineSpacing +
            sectionInset.left +
            sectionInset.right

        let searchedRect: CGRect = bounds
            .union(initialBounds)
            .insetBy(dx: -adjacentItemReach, dy: 0)

        let itemFrames: [CGRect] = layoutAttributesForElements(in: searchedRect)?
            .filter { $0.representedElementCategory == .cell }
            .map { $0.frame } ??
            []

        return math(scrollView: collectionView).targetContentOffsetX(
            initialContentOffsetX: initialBounds.origin.x,
            contentOffsetX: bounds.origin.x,
            proposedContentOffsetX: proposedContentOffsetX,
            velocityX: velocityX,

            itemCenterXs: itemFrames.map { $0.midX },
            visibleItemCenterXs: itemFrames.filter { $0.intersects(bounds) }.map { $0.midX }
        )
    }

    // MARK: Index
    /// Calculates index of center item when `UICollectionView` finishes deceleration.
    ///
    ///     func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
    ///         if let carouselFlowLayout = collectionView.collectionViewLayout as? CarouselUICollectionViewFlowLayout {
    ///             print(carouselFlowLayout.indexOfCenterItem(inDeceleratedEndedScrollView: scrollView))
    ///         }
    ///     }
    ///
    public func indexOfCenterItem(inDeceleratedEndedScrollView scrollView: UIScrollView) -> Int {
        math(scrollView: scrollView).indexOfCenterItem(
            itemWidth: itemSize.width,
            spacing: minimumLineSpacing,
            sectionInsetLeft: sectionInset.left,
            contentOffsetX: scrollView.contentOffset.x
        )
    }

    // MARK: Helpers
    private func math(scrollView: UIScrollView) -> CarouselUICollectionViewFlowLayoutMath {
        .init(containerWidth: scrollView.bounds.size.width)
    }

    private func isValid(collectionView: UICollectionView) -> Bool {
        guard scrollDirection == .horizontal else {
            Logger.default.error("'scrollDirection' must be set to 'horizontal' when using 'CarouselUICollectionViewFlowLayout'")
            return false
        }

#if !os(tvOS)
        guard !collectionView.isPagingEnabled else {
            Logger.default.error("'isPagingEnabled' must be set to 'false' when using 'CarouselUICollectionViewFlowLayout'")
            return false
        }
#endif

        if
            let flowDelegate = collectionView.delegate as? any UICollectionViewDelegateFlowLayout,
            delegateSupportsSizeForItem(flowDelegate: flowDelegate)
        {
            Logger.default.error("'collectionView(_:layout:sizeForItemAt:)' should not be implemented when using 'CarouselUICollectionViewFlowLayout'")
            return false
        }

        return true
    }

    private func delegateSupportsSizeForItem(
        flowDelegate: any UICollectionViewDelegateFlowLayout
    ) -> Bool {
        flowDelegate.responds(to: #selector((any UICollectionViewDelegateFlowLayout).collectionView(_:layout:sizeForItemAt:)))
    }
}

#if DEBUG

#Preview {
    final class ViewController:
        UIViewController,
        UICollectionViewDelegate, UICollectionViewDataSource
    {
        // MARK: Properties - Data
        private var data: [UIColor] = Array(repeating: [.red, .green, .blue], count: 3).flatMap { $0 }

        // MARK: Properties - Subviews
        private lazy var collectionView: UICollectionView = {
            let layout: CarouselUICollectionViewFlowLayout = .init(
                itemSize: CarouselUICollectionViewFlowLayoutItemSize(inset: 40, height: nil),
                spacing: 20
            )

            let collectionView: UICollectionView = .init(frame: .zero, collectionViewLayout: layout)

            collectionView.translatesAutoresizingMaskIntoConstraints = false

            collectionView.showsHorizontalScrollIndicator = false
#if !os(tvOS)
            collectionView.isPagingEnabled = false
#endif

            collectionView.delegate = self
            collectionView.dataSource = self

            collectionView.register(
                UICollectionViewCell.self,
                forCellWithReuseIdentifier: String(describing: UICollectionViewCell.self)
            )

            return collectionView
        }()

        // MARK: Lifecycle
        override func viewDidLoad() {
            super.viewDidLoad()

#if !(os(tvOS) || os(watchOS))
            view.backgroundColor = .systemBackground
#endif

            view.addSubview(collectionView)

            NSLayoutConstraint.activate([
                collectionView.heightAnchor.constraint(equalToConstant: 100),
                collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                collectionView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
            ])

            collectionView.reloadData()
        }

        // MARK: UI Scroll View Delegate
        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            if
                let carouselFlowLayout = collectionView.collectionViewLayout as? CarouselUICollectionViewFlowLayout
            {
                print(carouselFlowLayout.indexOfCenterItem(inDeceleratedEndedScrollView: scrollView))
            }
        }

        // MARK: UI Collection View Data Source
        func collectionView(
            _ collectionView: UICollectionView,
            numberOfItemsInSection section: Int
        ) -> Int {
            data.count
        }

        func collectionView(
            _ collectionView: UICollectionView,
            cellForItemAt indexPath: IndexPath
        ) -> UICollectionViewCell {
            let cell: UICollectionViewCell = collectionView.dequeueReusableCell(
                withReuseIdentifier: String(describing: UICollectionViewCell.self),
                for: indexPath
            )

            cell.contentView.backgroundColor = data[indexPath.row] // Unsafe (DEBUG)
            return cell
        }
    }

    return ViewController()
}

#endif

#endif
