//
//  UIView+DismissKeyboardOnOutsideTap.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/12/21.
//

#if canImport(UIKit) && !os(watchOS)

public import UIKit

extension UIView {
    // MARK: Dismissing Keyboard
    /// Dismisses keyboard on outside tap, by resigning the first responder.
    ///
    ///     override func viewDidLoad() {
    ///         super.viewDidLoad()
    ///         view.dismissKeyboardOnOutsideTap()
    ///     }
    ///
    public func dismissKeyboardOnOutsideTap() {
        let gesture: UITapGestureRecognizer = .init(
            target: self,
            action: #selector(endEditingOnOutsideTap)
        )

        gesture.cancelsTouchesInView = false

        addGestureRecognizer(gesture)
    }

    // MARK: Actions
    @objc
    private func endEditingOnOutsideTap() {
        endEditing(true)
    }
}

#endif
