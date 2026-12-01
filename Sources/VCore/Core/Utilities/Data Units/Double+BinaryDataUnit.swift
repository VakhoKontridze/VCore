//
//  Double+BinaryDataUnit.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 15.07.22.
//

nonisolated extension Double {
    /// Converts bytes to binary data unit.
    ///
    ///     let kibibytes: Double = 1024.binaryBytesConverted(to: .KiB) // 1
    ///
    public func binaryBytesConverted(
        to dataUnit: BinaryDataUnit
    ) -> Double {
        BinaryDataUnit.convert(self, .B, to: dataUnit)
    }
}
