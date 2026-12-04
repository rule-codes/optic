#if Macro
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Case {
        struct Macro: MemberMacro {}
    }

    extension Case.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(EnumDeclSyntax.self) else {
                throw MacroExpansionErrorMessage("@Cases applies to an enum declaration only.")
            }
            return Case.Derivation.expansion(of: declaration)
        }
    }
#endif
