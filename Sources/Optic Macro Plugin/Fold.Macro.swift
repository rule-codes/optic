#if Macro
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Fold {
        struct Macro: MemberMacro {}
    }

    extension Fold.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(EnumDeclSyntax.self) else {
                throw MacroExpansionErrorMessage("@Folds applies to an enum declaration only.")
            }
            return Fold.Derivation.expansion(of: declaration)
        }
    }
#endif
