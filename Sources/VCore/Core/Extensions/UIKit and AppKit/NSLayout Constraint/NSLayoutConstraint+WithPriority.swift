//
//  NSLayoutConstraint+WithPriority.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/13/21.
//

#if canImport(UIKit)
public import UIKit
#elseif canImport(AppKit)
public import AppKit
#endif

@available(watchOS, unavailable)
extension NSLayoutConstraint {
#if canImport(UIKit)
    /// Modifies and returns constraint with a given priority.
    ///
    ///     NSLayoutConstraint.activate([
    ///         view.widthAnchor.constraint(equalToConstant: 100).withPriority(.defaultHigh)
    ///     ])
    ///
    public func withPriority(
        _ priority: UILayoutPriority?
    ) -> NSLayoutConstraint {
        self.priority = priority ?? .required
        return self
    }
#endif

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
    /// Modifies and returns constraint with a given priority.
    ///
    ///     NSLayoutConstraint.activate([
    ///         view.widthAnchor.constraint(equalToConstant: 100).withPriority(.defaultHigh)
    ///     ])
    ///
    public func withPriority(
        _ priority: Priority?
    ) -> NSLayoutConstraint {
        self.priority = priority ?? .required
        return self
    }
#endif

    /// Modifies and returns constraint with a given priority value.
    ///
    ///     NSLayoutConstraint.activate([
    ///         view.widthAnchor.constraint(equalToConstant: 100).withPriority(500)
    ///     ])
    ///
    public func withPriority(
        _ value: CGFloat?
    ) -> NSLayoutConstraint {
#if canImport(UIKit)
        self.priority = value.map { UILayoutPriority(Float($0)) } ?? .required
#elseif canImport(AppKit)
        self.priority = value.map { Priority(Float($0)) } ?? .required
#endif

        return self
    }
}
