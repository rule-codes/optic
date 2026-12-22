#if Macro
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxMacros

    extension Field {
        struct Macro: MemberMacro, ExtensionMacro {}
    }

    extension Field.Macro {
        private static func problem(in structure: StructDeclSyntax) -> Swift::String? {
            if structure.inheritanceClause?.inheritedTypes.contains(where: {
                $0.type.trimmedDescription == "~Copyable"
            }) ?? false {
                return "@Fields does not support a noncopyable struct."
            }
            let patterned = structure.memberBlock.members
                .compactMap { $0.decl.as(VariableDeclSyntax.self) }
                .filter(Field.Derivation.stored)
                .contains { $0.bindings.contains { !$0.pattern.is(IdentifierPatternSyntax.self) } }
            if patterned {
                return "@Fields requires each stored instance property to use a simple identifier pattern."
            }
            return nil
        }

        static func expansion(
            of node: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo _: [TypeSyntax],
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            guard let declaration = declaration.as(StructDeclSyntax.self) else {
                context.diagnose(
                    Diagnostic(
                        node: node,
                        message: MacroExpansionErrorMessage("@Fields applies to a struct declaration only.")
                    )
                )
                return []
            }
            if let problem = problem(in: declaration) {
                context.diagnose(Diagnostic(node: node, message: MacroExpansionErrorMessage(problem)))
                return []
            }
            return Field.Derivation.expansion(of: declaration.publicized(by: context.lexicalContext))
        }

        static func expansion(
            of _: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) -> [ExtensionDeclSyntax] {
            guard let declaration = declaration.as(StructDeclSyntax.self), !protocols.isEmpty,
                problem(in: declaration) == nil,
                !declaration.isUnreachable(in: context.lexicalContext)
            else { return [] }
            return Field.Derivation.extensions(of: type, declaredBy: declaration)
        }
    }
#endif
