//
//  View+DecorateModal.swift
//
//
//  Created by Vakhtang Kontridze on 14.04.23.
//

#if canImport(UIKit) && !os(watchOS)

public import SwiftUI

extension View {
    /// Retrieves modal's top-most superview and `UITransitionView` for customization.
    ///
    /// This method assumes implementation details about presentation API,
    /// and could break in future OS releases.
    ///
    ///     @State private var isPresented: Bool = false
    ///
    ///     var body: some View {
    ///         Button("Present") {
    ///             isPresented = true
    ///         }
    ///         .fullScreenCover(isPresented: $isPresented) {
    ///             Color.accentColor
    ///                 .ignoresSafeArea()
    ///                 .onTapGesture { isPresented = false }
    ///                 .decorateModal { (modalSuperView, transitionView) in
    ///                     if
    ///                         let modalSuperView,
    ///                         let displayCornerRadius: CGFloat = modalSuperView.window?.screen.displayCornerRadius
    ///                     {
    ///                         modalSuperView.roundCorners(.layerMinYCorners, by: displayCornerRadius)
    ///                     }
    ///
    ///                     if let transitionView {
    ///                        transitionView.backgroundColor = .gray.withAlphaComponent(0.16)
    ///                     }
    ///                 }
    ///             }
    ///     }
    ///
    public func decorateModal(
        _ decorate: @escaping (_ modalSuperView: UIView?, _ transitionView: UIView?) -> Void
    ) -> some View {
        self
            .background {
                ModalDecoratorViewRepresentable(decorate: decorate)
                    .allowsHitTesting(false) // Avoids blocking gestures
            }
    }
}

private struct ModalDecoratorViewRepresentable: UIViewRepresentable {
    // MARK: Properties
    private let decorate: (_ modalSuperView: UIView?, _ transitionView: UIView?) -> Void

    // MARK: Initializers
    init(
        decorate: @escaping (_ modalSuperView: UIView?, _ transitionView: UIView?) -> Void
    ) {
        self.decorate = decorate
    }

    // MARK: UI View Representable
    func makeUIView(context: Context) -> ModalDecoratorView {
        .init(decorate: decorate)
    }

    func updateUIView(_ uiView: ModalDecoratorView, context: Context) {}
}

private final class ModalDecoratorView: UIView {
    // MARK: Properties
    private let decorate: (_ modalSuperView: UIView?, _ transitionView: UIView?) -> Void

    // MARK: Initializers
    init(
        decorate: @escaping (_ modalSuperView: UIView?, _ transitionView: UIView?) -> Void
    ) {
        self.decorate = decorate
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: Lifecycle
    override func didMoveToWindow() {
        super.didMoveToWindow()

        if window != nil {
            setUp()
        }
    }

    // MARK: Setup
    private func setUp() {
        let transitionViewChild: UIView? = Self.findSuperview(ofView: self) {
            $0.superview?.isUITransitionView == true
        }

        decorate(transitionViewChild, transitionViewChild?.superview)
    }

    // MARK: Helpers
    private static func findSuperview(
        ofView view: UIView,
        where predicate: (UIView) -> Bool
    ) -> UIView? {
        if predicate(view) {
            view
        } else if let superview: UIView = view.superview {
            findSuperview(ofView: superview, where: predicate)
        } else {
            nil
        }
    }
}

nonisolated extension UIView {
    fileprivate var isUITransitionView: Bool {
        String(describing: type(of: self)) == "UITransitionView"
    }
}

#if DEBUG

#if !os(visionOS) // `UIScreen.displayCornerRadius` not on visionOS

#Preview {
    @Previewable @State var isPresented: Bool = false

    Button("Present") {
        isPresented = true
    }
    .fullScreenCover(isPresented: $isPresented) {
        Color.accentColor
            .ignoresSafeArea()
            .onTapGesture { isPresented = false }
            .decorateModal { (modalSuperView, transitionView) in
                if
                    let modalSuperView,
                    let displayCornerRadius: CGFloat = modalSuperView.window?.screen.displayCornerRadius
                {
                    modalSuperView.roundCorners(.layerMinYCorners, by: displayCornerRadius)
                }

                if let transitionView {
                    transitionView.backgroundColor = UIColor.gray.withAlphaComponent(0.16)
                }
            }
    }
}

#endif

#endif

#endif
