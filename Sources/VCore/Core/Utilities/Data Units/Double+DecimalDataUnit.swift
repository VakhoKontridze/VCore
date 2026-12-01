//
//  Double+DecimalDataUnit.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 15.07.22.
//

nonisolated extension Double {
    /// Converts bytes to decimal data unit.
    ///
    ///     let kilobytes: Double = 1000.decimalBytesConverted(to: .kB) // 1
    ///
    public func decimalBytesConverted(
        to dataUnit: DecimalDataUnit
    ) -> Double {
        DecimalDataUnit.convert(self, .B, to: dataUnit)
    }
}
