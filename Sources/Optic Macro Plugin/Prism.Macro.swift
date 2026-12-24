#if Macro
    import Coproduct_Syntax
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Prism {
        struct Macro: MemberMacro, ExtensionMacro {
            static var formatMode: FormatMode { .disabled }
        }
    }

    extension Prism.Macro {
        static func expansion(
            of _: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [DeclSyntax] {
            guard let declaration = declaration.as(EnumDeclSyntax.self) else {
                throw MacroExpansionErrorMessage("@Prisms applies to an enum declaration only.")
            }
            if let problem = Coproduct.Analysis(declaration).problem(member: "prisms") {
                throw MacroExpansionErrorMessage("@Prisms " + problem)
            }
            return Prism.Derivation.expansion(of: declaration.publicized(by: context.lexicalContext))
        }

        static func expansion(
            of _: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws(MacroExpansionErrorMessage) -> [ExtensionDeclSyntax] {
            guard let declaration = declaration.as(EnumDeclSyntax.self), !protocols.isEmpty,
                Coproduct.Analysis(declaration).problem(member: "prisms") == nil,
                !declaration.isUnreachable(in: context.lexicalContext)
            else { return [] }
            return Prism.Derivation.extensions(of: type)
        }
    }
#endif
