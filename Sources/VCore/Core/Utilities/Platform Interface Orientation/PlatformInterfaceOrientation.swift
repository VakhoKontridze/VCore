//
//  PlatformInterfaceOrientation.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 22.07.25.
//

#if !(os(macOS) || os(tvOS) || os(watchOS) || os(visionOS))
public import UIKit
#endif

/// Platform interface orientation.
nonisolated public enum PlatformInterfaceOrientation: Sendable {
    // MARK: Cases
    /// Portrait.
    case portrait

    /// Landscape.
    case landscape

    // MARK: Initializers
    /// Initializes `PlatformInterfaceOrientation` from device orientation.
    @MainActor
    public static func initFromDeviceOrientation() -> Self {
#if os(macOS) || os(tvOS) || os(watchOS) || os(visionOS)
        .portrait
#else
        if UIDevice.current.orientation.isLandscape {
            .landscape
        } else {
            .portrait
        }
#endif
    }

#if !(os(macOS) || os(tvOS) || os(watchOS) || os(visionOS))
    /// Initializes `PlatformInterfaceOrientation` from interface orientation.
    public init(
        uiInterfaceOrientation: UIInterfaceOrientation
    ) {
        self = {
            if uiInterfaceOrientation.isLandscape {
                .landscape
            } else {
                .portrait
            }
        }()
    }
#endif
}
