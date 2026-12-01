//
//  InfiniteScrollingUITableViewDelegate.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 9/10/21.
//

#if canImport(UIKit) && !os(watchOS)

import Foundation

/// Allows the adopting delegate to respond to messages from `InfiniteScrollingUITableView`.
public protocol InfiniteScrollingUITableViewDelegate: AnyObject {
    /// Indicates that pagination did occur.
    func infiniteScrollingTableViewDidScrollToBottom(infiniteScrollingTableView: InfiniteScrollingUITableView)
}

#endif
