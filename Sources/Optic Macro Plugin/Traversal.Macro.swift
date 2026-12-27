#if Macro
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Traversal {
        struct Macro: MemberMacro {}
    }

    extension Traversal.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(StructDeclSyntax.self) else {
                throw MacroExpansionErrorMessage(macro: "Traversals", problem: "applies to a struct declaration only.")
            }
            return Traversal.Derivation.expansion(of: declaration)
        }
    }
#endif
