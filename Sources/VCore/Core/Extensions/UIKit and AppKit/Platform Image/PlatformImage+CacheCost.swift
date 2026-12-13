//
//  PlatformImage+CacheCost.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

nonisolated extension PlatformImage {
    var cacheCost: Int {
        .init(
            size.width * scale *
            size.height * scale *
            4
        )
    }
}

#if canImport(AppKit) && !targetEnvironment(macCatalyst)

nonisolated extension NSImage {
    fileprivate var scale: CGFloat {
        guard let representation: NSImageRep = representations.first else {
            return 1
        }

        let pixelWidth: CGFloat = .init(representation.pixelsWide)

        let pointWidth: CGFloat = size.width

        guard pointWidth > 0 else {
            return 1
        }

        return pixelWidth / pointWidth
    }
}

#endif
