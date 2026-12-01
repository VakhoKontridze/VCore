//
//  URLMacro_InitWithString.swift
//  VCoreMacrosImplementation
//
//  Created by Vakhtang Kontridze on 07.01.24.
//

#if !(os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))

import Foundation
import SwiftDiagnostics
import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

nonisolated struct URLMacro_InitWithString: ExpressionMacro {
    static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        // Macro parameters
        let (urlString, urlStringExpression): (String, ExprSyntax) = try urlStringParameter(
            node: node
        )

        // Checks compilation
        guard
            URL(string: urlString) != nil
        else {
            throw RawStringError("Invalid 'urlString' parameter")
        }

        // Macro expansion result
        return "URL(string: \(urlStringExpression))!" // Checked in advance
    }

    private static func urlStringParameter(
        node: some FreestandingMacroExpansionSyntax
    ) throws -> (String, ExprSyntax) {
        guard
            let parameter: LabeledExprSyntax = node
                .arguments
                .first // Only one argument, with no name
        else {
            throw RawStringError("Invalid 'urlString' parameter")
        }

        guard
            let value: String = parameter
                .expression
                .as(StringLiteralExprSyntax.self)?
                .representedLiteralValue
        else {
            throw RawStringError("Invalid 'urlString' parameter")
        }

        return (value, parameter.expression)
    }
}

#endif
