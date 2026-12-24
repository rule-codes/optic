#if Macro
    import Coproduct_Syntax
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Fold {
        struct Macro: MemberMacro {
            static var formatMode: FormatMode { .disabled }
        }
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
            if let problem = Coproduct.Analysis(declaration).problem(member: "folds") {
                throw MacroExpansionErrorMessage("@Folds " + problem)
            }
            return Fold.Derivation.expansion(of: declaration)
        }
    }
#endif
