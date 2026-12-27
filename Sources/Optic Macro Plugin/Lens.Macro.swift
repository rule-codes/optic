#if Macro
    import SwiftSyntax
    import SwiftSyntaxMacros
    import Algebra_Shape_Syntax

    extension Lens {
        struct Macro: MemberMacro {}
    }

    extension Lens.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(StructDeclSyntax.self) else {
                throw MacroExpansionErrorMessage(macro: "Lenses", problem: "applies to a struct declaration only.")
            }
            let analysis = Algebra.Shape.Syntax.Properties(declaration, memberwise: .required)
            if let diagnostic = analysis.diagnostics.first {
                throw MacroExpansionErrorMessage(macro: "Lenses", problem: diagnostic + ".")
            }
            return Lens.Derivation.expansion(analysis)
        }
    }
#endif
