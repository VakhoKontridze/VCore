//
//  ModalPresenterInternalContext.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 10.07.24.
//

import Combine
import SwiftUI

final class ModalPresenterInternalContext {
    // MARK: Properties
    let onPresentSubject: PassthroughSubject<PresentationData, Never> = .init()
    let onUpdateSubject: PassthroughSubject<UpdateData, Never> = .init()
    let onDismissSubject: PassthroughSubject<DismissData, Never> = .init()

    // MARK: Initializers
    init() {}

    // MARK: Types
    struct PresentationData {
        let link: ModalPresenterLink
        let appearance: ModalPresenterLinkAppearance
        let view: () -> AnyView
        let completion: () -> Void
    }

    struct UpdateData {
        let link: ModalPresenterLink
        let appearance: ModalPresenterLinkAppearance
        let view: () -> AnyView
    }

    struct DismissData {
        let link: ModalPresenterLink
        let completion: () -> Void
    }
}
