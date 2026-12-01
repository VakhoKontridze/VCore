//
//  NSAttributedString+InitWithAttributedStrings.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12.07.22.
//

public import Foundation

nonisolated extension NSAttributedString {
    /// Initializes `NSAttributedString` with child `NSAttributedString` components.
    ///
    ///     let label: UILabel = .init()
    ///
    ///     label.attributedText = NSAttributedString(attributedStrings: [
    ///         NSAttributedString(
    ///             string: "Hello, ",
    ///             attributes: [
    ///                 NSAttributedString.Key.foregroundColor: UIColor.label as Any,
    ///                 NSAttributedString.Key.font: UIFont.systemFont(ofSize: 13) as Any
    ///             ]
    ///         ),
    ///         NSAttributedString(
    ///             string: "World",
    ///             attributes: [
    ///                 NSAttributedString.Key.foregroundColor: UIColor.label as Any,
    ///                 NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 13) as Any
    ///             ]
    ///         )
    ///     ])
    ///
    public convenience init(
        attributedStrings: [NSAttributedString]
    ) {
        self.init(attributedString: {
            let mutableAttributedString: NSMutableAttributedString = .init()
            attributedStrings.forEach { mutableAttributedString.append($0) }
            return mutableAttributedString
        }())
    }
}
