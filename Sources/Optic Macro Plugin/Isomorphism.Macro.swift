#if Macro
    import SwiftSyntax
    import SwiftSyntaxMacros
    import Algebra_Shape_Macro_Support

    extension Isomorphism {
        struct Macro: MemberMacro {}
    }

    extension Isomorphism.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in _: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(StructDeclSyntax.self) else {
                throw MacroExpansionErrorMessage("@Isomorphism applies to a struct declaration only.")
            }
            let analysis = Algebra.Shape.Syntax.Properties.init(declaration, memberwise: .required)
            if let diagnostic = analysis.diagnostics.first {
                throw MacroExpansionErrorMessage("@Isomorphism " + diagnostic + ".")
            }
            return Isomorphism.Derivation.expansion(analysis)
        }
    }
#endif
