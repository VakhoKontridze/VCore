//
//  ConfirmationDialogButtonConvertible.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 01.05.23.
//

public import SwiftUI

/// Type that allows for conversion to `ConfirmationDialogButtonProtocol`.
public protocol ConfirmationDialogButtonConvertible {
    /// Converts self to `ConfirmationDialogButtonProtocol` `Array`.
    func toButtons() -> [any ConfirmationDialogButtonProtocol]
}

extension [any ConfirmationDialogButtonProtocol]: ConfirmationDialogButtonConvertible {
    public func toButtons() -> [any ConfirmationDialogButtonProtocol] {
        self
    }
}

extension Never: ConfirmationDialogButtonConvertible {
    public func toButtons() -> [any ConfirmationDialogButtonProtocol] {
        switch self {}
    }
}

extension EmptyView: ConfirmationDialogButtonConvertible {
    public func toButtons() -> [any ConfirmationDialogButtonProtocol] {
        []
    }
}
