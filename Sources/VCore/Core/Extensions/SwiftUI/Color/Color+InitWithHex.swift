//
//  Color+InitWithHex.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 20.05.23.
//

public import SwiftUI
import VCoreShared

nonisolated extension Color {
    /// Initializes `Color` with a hex `String`.
    ///
    /// `hex` parameter must have `6` characters.
    ///
    ///     let color: Color? = .init(hex: "#007AFF")
    ///
    public init?(
        _ colorSpace: RGBColorSpace = .sRGB,
        hex string: String,
        opacity: CGFloat = 1
    ) {
        guard
            let values: (red: CGFloat, green: CGFloat, blue: CGFloat) = string._hexColorRGBValues()
        else {
            return nil
        }

        self.init(
            colorSpace,
            red: values.red,
            green: values.green,
            blue: values.blue,
            opacity: opacity
        )
    }
}

nonisolated extension Color {
    /// Initializes `Color` with a hex `UInt`
    ///
    /// `hex` parameter must have `6` digits.
    ///
    ///     let color: Color = .init(hex: 0x007AFF)
    ///
    public init(
        _ colorSpace: RGBColorSpace = .sRGB,
        hex uInt: UInt,
        opacity: CGFloat = 1
    ) {
        let values: (red: CGFloat, green: CGFloat, blue: CGFloat) = uInt._hexColorRGBValues()

        self.init(
            colorSpace,
            red: values.red,
            green: values.green,
            blue: values.blue,
            opacity: opacity
        )
    }
}

#if DEBUG

#Preview {
    VStack {
        Color(hex: "#007AFF")
        Color(hex: 0x007AFF)
    }
}

#endif
