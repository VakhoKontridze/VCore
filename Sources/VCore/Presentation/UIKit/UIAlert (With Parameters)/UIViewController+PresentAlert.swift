//
//  UIViewController+PresentAlert.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 04.10.21.
//

#if canImport(UIKit) && !os(watchOS)

public import UIKit

extension UIViewController {
    /// Protocol for presenting a `UIAlert`.
    ///
    ///     final class ViewController: UIViewController {
    ///         func present() {
    ///             presentAlert(
    ///                 parameters: UIAlertParameters(
    ///                     title: "Lorem Ipsum",
    ///                     message: "Lorem ipsum dolor sit amet",
    ///                     actions: {
    ///                         UIAlertButton(
    ///                             action: { print("Confirmed") },
    ///                             title: "Confirm"
    ///                         )
    ///
    ///                         UIAlertButton(
    ///                             action: { print("Cancelled") },
    ///                             title: "Cancel",
    ///                             style: .cancel
    ///                         )
    ///                     }
    ///                 )
    ///             )
    ///         }
    ///     }
    ///
    public func presentAlert(
        parameters: UIAlertParameters
    ) {
        present(
            UIAlertController(parameters: parameters),
            animated: true,
            completion: nil
        )
    }
}

#if DEBUG

#Preview {
    final class ViewController: UIViewController {
        // MARK: Lifecycle
        override func viewDidLoad() {
            super.viewDidLoad()

            let button: UIButton = .init()
            button.translatesAutoresizingMaskIntoConstraints = false
            button.setTitle("Present", for: .normal)
            button.setTitleColor(UIColor.systemBlue, for: .normal)

            button.addAction(
                UIAction { [weak self] _ in self?.onPresent() },
                for: .touchUpInside
            )

            view.addSubview(button)

            NSLayoutConstraint.activate([
                button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                button.centerYAnchor.constraint(equalTo: view.centerYAnchor)
            ])
        }

        // MARK: Actions
        private func onPresent() {
            presentAlert(
                parameters: UIAlertParameters(
                    title: "Lorem Ipsum",
                    message: "Lorem ipsum dolor sit amet",
                    actions: {
                        UIAlertButton(
                            action: { print("Confirmed") },
                            title: "Confirm"
                        )

                        UIAlertButton(
                            action: { print("Cancelled") },
                            title: "Cancel",
                            style: .cancel
                        )
                    }
                )
            )
        }
    }

    return ViewController()
}

#endif

#endif
