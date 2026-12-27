#if Macro
    import Coproduct_Syntax
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Case {
        struct Macro: MemberMacro {}
    }

    extension Case.Macro {
        private static func missing(in declaration: EnumDeclSyntax) -> String? {
            let attributes = Attribute.names(declaration.attributes)
            let written = declaration.memberBlock.members
                .compactMap { $0.decl.as(VariableDeclSyntax.self) }
                .flatMap { $0.bindings.map(\.pattern.trimmedDescription) }
            for (macro, member) in [("Prisms", "prisms"), ("Folds", "folds")]
            where !attributes.contains(macro) && !written.contains(member) {
                return "requires @\(macro) on the same enum, or a `\(member)` declared in it."
            }
            return nil
        }

        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(EnumDeclSyntax.self) else {
                throw MacroExpansionErrorMessage(macro: "Cases", problem: "applies to an enum declaration only.")
            }
            if let problem = Coproduct.Analysis(declaration).problem(member: "cases") ?? missing(in: declaration) {
                throw MacroExpansionErrorMessage(macro: "Cases", problem: problem)
            }
            return Case.Derivation.expansion(of: declaration)
        }
    }
#endif
