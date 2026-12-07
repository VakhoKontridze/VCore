//
//  PlatformTypes.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 16/5/26.
//

public import SwiftUI

#if canImport(UIKit)

public typealias PlatformImage = UIImage
public typealias PlatformColor = UIColor

#elseif canImport(AppKit)

public typealias PlatformImage = NSImage
public typealias PlatformColor = NSColor

#else

#error("Unsupported platform")

#endif
