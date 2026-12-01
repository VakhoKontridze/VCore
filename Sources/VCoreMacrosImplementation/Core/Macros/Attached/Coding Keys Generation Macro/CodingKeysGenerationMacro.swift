//
//  CodingKeysGenerationMacro.swift
//  VCoreMacrosImplementation
//
//  Created by Vakhtang Kontridze on 08.01.24.
//

#if !(os(iOS) || os(tvOS) || os(watchOS) || os(visionOS))

import Foundation
import SwiftDiagnostics
import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import VCoreShared

nonisolated struct CodingKeysGenerationMacro: MemberMacro {
    // MARK: Member Macro
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        // Macro parameters
        let accessLevelModifier: AccessLevelModifierKeyword
        do {
            accessLevelModifier = try accessLevelModifierParameter(
                attribute: node,
                declaration: declaration,
                context: context
            )

        } catch {
            return []
        }

        let isNonIsolated: Bool = isNonIsolated(declaration: declaration)

        // Properties
        var properties: [PropertyData] = []
        for member in declaration.memberBlock.members {
            do {
                guard
                    let property: PropertyData = try property(member: member, context: context)
                else {
                    continue
                }

                properties.append(property)

            } catch {
                return []
            }
        }

        // Macro expansion result
        return result(
            accessLevelModifier: accessLevelModifier,
            isNonIsolated: isNonIsolated,
            properties: properties
        )
    }

    // MARK: Macro Parameters
    private static func accessLevelModifierParameter(
        attribute: AttributeSyntax,
        declaration: some DeclGroupSyntax,
        context: some MacroExpansionContext
    ) throws -> AccessLevelModifierKeyword {
        guard
            let parameter: LabeledExprSyntax = attribute
                .arguments?
                .toArgumentListGetAssociatedValue()?
                .first(where: { $0.label?.trimmedDescription == "accessLevelModifier" }),
            !parameter.expression.is(NilLiteralExprSyntax.self)
        else {
            let inheritedValue: AccessLevelModifierKeyword? = .allCases.first { aCase in
                declaration.modifiers.contains { modifier in
                    modifier.name.tokenKind.toKeywordAssociatedValue() == aCase.swiftSyntaxKeyword
                }
            }

            return inheritedValue ?? AccessLevelModifierKeyword.default
        }

        guard
            let valueString: String = parameter
                .expression
                .as(MemberAccessExprSyntax.self)?
                .declName
                .baseName
                .trimmedDescription,
            let value: AccessLevelModifierKeyword = .init(rawValue: valueString)
        else {
            let error: RawStringError = .init("Invalid 'accessLevelModifier' parameter")
            context.addDiagnostics(from: error, node: parameter)
            throw error
        }

        return value
    }

    private static func isNonIsolated(
        declaration: some DeclGroupSyntax
    ) -> Bool {
        declaration.modifiers.contains { $0.name.tokenKind == .keyword(.nonisolated) }
    }

    // MARK: Parameters
    private static func property(
        member: MemberBlockItemSyntax,
        context: some MacroExpansionContext
    ) throws -> PropertyData? {
        // `CKGProperty`
        guard
            let propertyMacro: AttributeSyntax = member
                .decl
                .asProtocol((any WithAttributesSyntax).self)?
                .attributes
                .first(where: { attribute in
                    attribute
                        .as(AttributeSyntax.self)?
                        .attributeName
                        .as(IdentifierTypeSyntax.self)?
                        .trimmedDescription == "CKGProperty"
                })?
                .as(AttributeSyntax.self)
        else {
            return nil
        }

        // Limits declaration to variables
        guard
            let propertyDeclaration: VariableDeclSyntax = member.decl.as(VariableDeclSyntax.self)
        else {
            let error: RawStringError = .init(
                "'CKGProperty' macro can only be applied to variables"
            )

            context.addDiagnostics(from: error, node: propertyMacro)
            throw error
        }

        // Limits declaration to one property per line
        guard
            propertyDeclaration.bindings.count == 1,
            let propertyBinding: PatternBindingListSyntax.Element = propertyDeclaration.bindings.first
        else {
            let error: RawStringError = .init("Only one property declaration is allowed per line")
            context.addDiagnostics(from: error, node: propertyMacro)
            throw error
        }

        // Skips computed properties
        guard
            propertyBinding.accessorBlock == nil
        else {
            let error: RawStringError = .init(
                "'CKGProperty' macro can not be applied to computed properties"
            )

            context.addDiagnostics(from: error, node: propertyMacro)
            throw error
        }

        // Property name
        guard
            let propertyName: String = propertyBinding
                .pattern
                .as(IdentifierPatternSyntax.self)?
                .identifier
                .trimmedDescription
        else {
            let error: RawStringError = .init("Invalid property name")
            context.addDiagnostics(from: error, node: propertyMacro)
            throw error
        }

        // Property key
        let propertyKey: String? = try {
            guard
                let parameter: LabeledExprSyntax = propertyMacro
                    .arguments?
                    .as(LabeledExprListSyntax.self)?
                    .first // Only one argument, with no name
            else {
                return nil // Default value
            }

            guard
                let value: String = parameter
                    .expression
                    .as(StringLiteralExprSyntax.self)?
                    .segments
                    .first?
                    .as(StringSegmentSyntax.self)?
                    .content
                    .trimmedDescription
            else {
                let error: RawStringError = .init("Invalid coding key")
                context.addDiagnostics(from: error, node: propertyMacro)
                throw error
            }

            return value
        }()

        // Result
        return PropertyData(name: propertyName, key: propertyKey)
    }

    // MARK: Result
    private static func result(
        accessLevelModifier: AccessLevelModifierKeyword,
        isNonIsolated: Bool,
        properties: [PropertyData]
    ) -> [DeclSyntax] {
        var result: [DeclSyntax] = []

        let prefix: String = "\(accessLevelModifier)\(isNonIsolated ? " nonisolated" : "") "

        do {
            var string: String = ""

            string.append("\(prefix)enum CodingKeys: String, CodingKey {")
            string.append("\n")

            for property in properties {
                if
                    let key: String = property.key
                {
                    string.append("case \(property.name) = \"\(key)\"")
                } else {
                    string.append("case \(property.name)")
                }

                string.append("\n")
            }

            string.append("}")
            string.append("\n")

            result.append("\(raw: string)")
        }

        return result
    }

    // MARK: Types
    nonisolated private struct PropertyData {
        let name: String
        let key: String?
    }
}

#endif
