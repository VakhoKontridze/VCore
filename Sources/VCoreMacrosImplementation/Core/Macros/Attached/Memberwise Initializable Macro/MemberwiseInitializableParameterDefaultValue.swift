//
//  MemberwiseInitializableParameterDefaultValue.swift
//  VCoreMacrosImplementation
//
//  Created by Vakhtang Kontridze on 23.05.24.
//

import Foundation

nonisolated enum MemberwiseInitializableParameterDefaultValue {
    // MARK: Cases
    case value(String)
    case `nil`
    case omit

    // MARK: Types
    // As written at the macro's use
    nonisolated enum CaseName: String {
        case value
        case `nil`
        case omit
    }
}
