//
//  PlatformTypes.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

public import SwiftUI

#if canImport(UIKit)
public typealias PlatformImage = UIImage
#elseif canImport(AppKit)
public typealias PlatformImage = NSImage
#else
#error("Unsupported platform")
#endif

#if canImport(UIKit)
public typealias PlatformColor = UIColor
#elseif canImport(AppKit)
public typealias PlatformColor = NSColor
#else
#error("Unsupported platform")
#endif
