//
//  String+HexColorRGBValues.swift
//  VCoreShared
//
//  Created by Vakhtang Kontridze on 08.01.24.
//

package import Foundation

nonisolated extension String {
    package func _hexColorRGBValues() -> (red: CGFloat, green: CGFloat, blue: CGFloat)? {
        var string: String = trimmingCharacters(in: .whitespacesAndNewlines)
        if string.hasPrefix("#") { _ = string.removeFirst() }

        guard
            string.count == 6,
            string.allSatisfy({ $0.isASCII && $0.isHexDigit }),
            let int: UInt64 = .init(string, radix: 16)
        else {
            return nil
        }

        let mask: UInt64 = 0x00_00FF

        let red: CGFloat = CGFloat((int >> 16) & mask) / 255
        let green: CGFloat = CGFloat((int >> 8) & mask) / 255
        let blue: CGFloat = CGFloat(int & mask) / 255

        return (red, green, blue)
    }
}
