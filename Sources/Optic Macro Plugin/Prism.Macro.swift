#if Macro
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Prism {
        struct Macro: MemberMacro, ExtensionMacro {}
    }

    extension Prism.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(EnumDeclSyntax.self) else {
                throw MacroExpansionErrorMessage("@Prisms applies to an enum declaration only.")
            }
            return Prism.Derivation.expansion(of: declaration)
        }

        static func expansion(
            of _: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [ExtensionDeclSyntax] {
            guard declaration.is(EnumDeclSyntax.self), !protocols.isEmpty else { return [] }
            return Prism.Derivation.extensions(of: type)
        }
    }
#endif
