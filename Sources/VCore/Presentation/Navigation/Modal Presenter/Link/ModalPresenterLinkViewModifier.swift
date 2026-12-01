//
//  ModalPresenterLinkViewModifier.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29.05.25.
//

import Combine
import SwiftUI

struct ModalPresenterLinkViewModifier<ModalContent>: ViewModifier where ModalContent: View {
    // MARK: Properties - Appearance
    private let appearance: ModalPresenterLinkAppearance

    // MARK: Properties - State
    @Binding private var isPresented: Bool

    // MARK: Properties - Action
    private let onPresent: (() -> Void)?
    private let onDismiss: (() -> Void)?

    // MARK: Properties - Content
    private let modalContent: () -> ModalContent

    // MARK: Properties - Link
    private let link: ModalPresenterLink

    // MARK: Properties - Presentation
    @State private var internalContext: ModalPresenterInternalContext

    // MARK: Initializers
    init(
        link: ModalPresenterLink,
        appearance: ModalPresenterLinkAppearance,
        isPresented: Binding<Bool>,
        onPresent: (() -> Void)?,
        onDismiss: (() -> Void)?,
        @ViewBuilder content modalContent: @escaping () -> ModalContent
    ) {
        self.link = link
        self.appearance = appearance
        self._isPresented = isPresented
        self.onPresent = onPresent
        self.onDismiss = onDismiss
        self.modalContent = modalContent

        self._internalContext = State(
            wrappedValue: ModalPresenterInternalContextRegistrar.shared.resolve(
                key: ModalPresenterInternalContextKey(link: link)
            )
        )
    }

    // MARK: Body
    func body(content: Content) -> some View {
        updateModal()

        return content
            .onChange(of: isPresented, initial: true) { (_, newValue) in
                if newValue {
                    presentModal()
                } else {
                    dismissModal()
                }
            }
            .onDisappear(perform: onDisappear)
    }

    // MARK: Lifecycle
    private func onDisappear() {
        if appearance.dismissesModalWhenLinkDisappears {
            isPresented = false
            dismissModal() // Needed, despite setting flag to `false`
        }
    }

    // MARK: Actions
    private func presentModal() {
        internalContext.onPresentSubject.send(
            ModalPresenterInternalContext.PresentationData(
                link: link,
                appearance: appearance,
                view: { modalContent().eraseToAnyView() },
                completion: { onPresent?() }
            )
        )
    }

    private func updateModal() {
        internalContext.onUpdateSubject.send(
            ModalPresenterInternalContext.UpdateData(
                link: link,
                appearance: appearance,
                view: { modalContent().eraseToAnyView() }
            )
        )
    }

    private func dismissModal() {
        internalContext.onDismissSubject.send(
            ModalPresenterInternalContext.DismissData(
                link: link,
                completion: { onDismiss?() }
            )
        )
    }
}

#if DEBUG

#Preview {
    @Previewable @State var isPresented: Bool = true

    let backgroundColor: Color? = {
#if os(visionOS)
        Color.clear
#else
        nil
#endif
    }()

    let contentColor: Color = {
#if os(tvOS)
        Color.blue
#elseif os(watchOS)
        Color.blue
#else
        Color.accentColor
#endif
    }()

    return ZStack {
        backgroundColor

        Button("Present") {
            isPresented = true
        }
        .modal(
            link: ModalPresenterLink(linkID: "modal"),
            isPresented: $isPresented
        ) {
            contentColor
        }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .modalPresenterRoot()
}

extension View {
    func modal<Content>(
        link: ModalPresenterLink,
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View
        where Content: View
    {
        self
            .modalPresenterLink(
                link: link,
                isPresented: isPresented
            ) {
                Modal(isPresented: isPresented, content: content)
            }
    }
}

private struct Modal<Content>: View where Content: View {
    // MARK: Properties - Appearance
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    // MARK: Properties - Presentation API
    @Binding var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Content
    let content: () -> Content

    // MARK: Body
    var body: some View {
        let backgroundColor: Color = {
#if os(iOS)
            Color(uiColor: UIColor .systemBackground)
#elseif os(macOS)
            Color(nsColor: NSColor.windowBackgroundColor)
#elseif os(tvOS)
            Color.dynamic(Color.white, Color.black)
#elseif os(watchOS)
            Color.black
#elseif os(visionOS)
            Color(uiColor: UIColor.systemBackground)
#else
#error("Unsupported platform")
#endif
        }()

        let dimension: CGFloat = {
#if os(iOS)
            300
#elseif os(macOS)
            250
#elseif os(tvOS)
            750
#elseif os(watchOS)
            150
#elseif os(visionOS)
            500
#else
#error("Unsupported platform")
#endif
        }()

        return ZStack {
            backgroundColor

            content()
                .padding()
        }
        .frame(dimension: dimension)
        .clipped()

        .compositingGroup() // For shadow
        .shadow(
            color: Color.black.opacity(0.15),
            radius: 10
        )

        .offset(y: isPresentedInternally ? 0 : (modalPresenterContext.containerSize.height + dimension)/2)

        .onReceive(modalPresenterContext.onPresentPublisher, perform: onPresent)
        .onReceive(modalPresenterContext.onDismissPublisher, perform: onDismiss)
        .onReceive(modalPresenterContext.onDimmingViewTapActionPublisher, perform: onTapDimmingView)
    }

    private func onTapDimmingView() {
        isPresented = false
    }

    private func onPresent() {
        withAnimation(
            .easeInOut(duration: 0.3),
            { isPresentedInternally = true }
        )
    }

    private func onDismiss(
        completion: @escaping () -> Void
    ) {
        withAnimation(
            .easeInOut(duration: 0.3),
            { isPresentedInternally = false },
            completion: completion
        )
    }
}

#endif
