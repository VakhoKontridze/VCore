//
//  ModalPresenterContext.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 4/14/22.
//

public import Combine
public import SwiftUI

/// Presentation context embedded in environment of modals presented via Modal Presenter.
@Observable
public final class ModalPresenterContext {
    // MARK: Properties - Identification
    /// Link.
    @ObservationIgnored public let link: ModalPresenterLink

    // MARK: Properties - Appearance
    /// Interface orientation.
    public internal(set) var interfaceOrientation: PlatformInterfaceOrientation = .portrait

    /// Container size.
    public internal(set) var containerSize: CGSize = .zero

    /// Safe area insets.
    ///
    /// Insets don't include the keyboard, which a modal follows through `keyboardInset`,
    /// or through `ModalPresenterRootAppearance.keyboardResponsivenessStrategy` while it holds focus.
    public internal(set) var safeAreaInsets: EdgeInsets = .init()

    /// Height that keyboard covers above the bottom safe area inset, or `0` when keyboard is hidden.
    ///
    /// Root moves only the modal that holds focus.
    /// A modal pinned to the bottom edge that doesn't hold focus, such as a toast, can add this value to stay above keyboard.
    public internal(set) var keyboardInset: CGFloat = 0

    /// Animation of the latest keyboard change, with which `keyboardInset` can be animated.
    public internal(set) var keyboardAnimation: Animation?

    // MARK: Properties - Present
    @ObservationIgnored let onPresentSubject: PassthroughSubject<Void, Never> = .init()

    /// `Publisher` that emits notification when modal should be internally presented.
    @ObservationIgnored public var onPresentPublisher: AnyPublisher<Void, Never> { onPresentSubject.eraseToAnyPublisher() }

    // MARK: Properties - Dismiss
    @ObservationIgnored let onDismissSubject: PassthroughSubject</*completion:*/() -> Void, Never> = .init()

    /// `Publisher` that emits notification when modal should be internally dismissed.
    ///
    /// `Publisher` passes a completion block that must be called when animation finishes.
    @ObservationIgnored public var onDismissPublisher: AnyPublisher</*completion:*/() -> Void, Never> { onDismissSubject.eraseToAnyPublisher() }

    // MARK: Properties - Dimming View Tap Action
    @ObservationIgnored let onDimmingViewTapActionSubject: PassthroughSubject<Void, Never> = .init()

    /// `Publisher` that emits notification when dimming view is tapped.
    ///
    /// Will only be called if `ModalPresenterRootAppearance.dimmingViewTapAction` is set to `sendActionToTopmostModal`.
    @ObservationIgnored public var onDimmingViewTapActionPublisher: AnyPublisher<Void, Never> { onDimmingViewTapActionSubject.eraseToAnyPublisher() }

    // MARK: Initializers
    init(
        link: ModalPresenterLink
    ) {
        self.link = link
    }
}
