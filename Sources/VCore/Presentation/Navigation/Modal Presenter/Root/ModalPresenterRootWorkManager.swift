//
//  ModalPresenterRootWorkManager.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29.05.25.
//

import Combine
import Foundation

// When work is received in Modal Presenter root (such as present, update, or dismiss)
// they have to be buffered before important data is read from the environment.
// In addition, it provides serialization.
final class ModalPresenterRootWorkManager {
    // MARK: Properties
    private var queue: [Work] = []

    private var isEnabled: Bool = false
    private var isRunning: Bool = false

    let workSubject: PassthroughSubject<Work, Never> = .init()

    // MARK: Initializers
    init() {}

    // MARK: Operations
    func addWork(
        _ work: Work
    ) {
        queue.append(work)
        executeWork()
    }

    func setIsEnabled(
        _ isEnabled: Bool
    ) {
        self.isEnabled = isEnabled
        executeWork()
    }

    // MARK: Helpers
    private func executeWork() {
        guard isEnabled else { return }
        guard !isRunning else { return }
        guard !queue.isEmpty else { return }

        isRunning = true
        let work: Work = queue.removeFirst()
        workSubject.send(work)
        isRunning = false

        executeWork()
    }

    // MARK: Types
    nonisolated enum Work {
        case present(ModalPresenterInternalContext.PresentationData)
        case update(ModalPresenterInternalContext.UpdateData)
        case dismiss(ModalPresenterInternalContext.DismissData)
    }
}
