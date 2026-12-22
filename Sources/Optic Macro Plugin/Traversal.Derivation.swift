#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Algebra_Shape_Syntax

    extension Traversal {
        enum Derivation {}
    }

    extension Traversal.Derivation {
        static func expansion(of structure: StructDeclSyntax) -> [DeclSyntax] {
            let analysis = Algebra.Shape.Syntax.Properties(structure, memberwise: .required)
            guard analysis.diagnostics.isEmpty else {
                return [DeclSyntax(stringLiteral: "#error(\"@Traversals " + analysis.diagnostics.joined(separator: "; ") + "\")")]
            }
            guard Attribute.names(structure.attributes).contains("Lenses") else {
                return ["#error(\"@Traversals requires @Lenses on the same source declaration; it cannot attach a macro to its own type.\")"]
            }
            let whole = structure.name.text
            let type = Access(type: structure.modifiers)
            let access = type.prefix
            let isolation = Attribute.globalActor(of: structure).map { "\($0) " } ?? ""
            let dependent = Spelling.dependent(whole, members: structure.memberBlock.members)
            let concealed = Spelling.concealed(in: structure.memberBlock.members)
            let generic = structure.genericParameterClause?.parameters.first
            let parameter =
                structure.genericParameterClause?.parameters.count == 1 && structure.genericWhereClause == nil
                    && (generic?.inheritedType == nil || generic?.inheritedType?.trimmedDescription == "Sendable") ? generic?.name.text : nil
            let constraint = generic?.inheritedType?.trimmedDescription == "Sendable" ? ": Sendable" : ""
            let replacement = Spelling.replacement(avoiding: [whole, parameter ?? ""])
            let fields = analysis.fields.map {
                (name: $0.name, type: Spelling.type($0.type, whole: whole), declaration: $0.declaration)
            }
            let mentioning = Set(
                fields.filter { field in
                    parameter.map { Spelling.mentions(field.type, any: dependent.union([$0])) } ?? false
                }.map(\.name)
            )
            let members = fields.compactMap { field -> String? in
                guard !Spelling.mentions(field.type, any: concealed), let element = element(of: field.type) else {
                    return nil
                }
                let modifier = Access(setterOf: field.declaration.modifiers).prefix(within: type)
                var member = """
                    \(modifier)var \(field.name): Optic<\(whole), \(whole), \(element), \(element)>.Traversal {
                        Optic<\(whole), \(whole), [\(element)], [\(element)]>.Traversal(\(whole).lenses.\(field.name)).appending(.each)
                    }
                    """
                if let parameter, element == parameter,
                    mentioning.subtracting([field.name]).isEmpty
                {
                    member += """

                        \(modifier)func \(field.name)<\(replacement)\(constraint)>(to _: \(replacement).Type) -> Optic<\(whole)<\(parameter)>, \(whole)<\(replacement)>, \(parameter), \(replacement)>.Traversal {
                            Optic<\(whole)<\(parameter)>, \(whole)<\(replacement)>, [\(parameter)], [\(replacement)]>.Traversal(\(whole).lenses.\(field.name)(to: \(replacement).self)).appending(.each)
                        }
                        """
                }
                return member
            }
            return [
                DeclSyntax(
                    stringLiteral: """
                        \(isolation)\(access)struct Traversals {
                            \(members.joined(separator: "\n"))
                        }
                        \(isolation)\(access)static var traversals: Traversals { .init() }
                        """
                )
            ]
        }

        private static func element(of type: String) -> String? {
            let syntax = TypeSyntax(stringLiteral: type)
            if let array = syntax.as(ArrayTypeSyntax.self) { return array.element.trimmedDescription }
            let clause: GenericArgumentClauseSyntax?
            if let identifier = syntax.as(IdentifierTypeSyntax.self), identifier.name.text == "Array" {
                clause = identifier.genericArgumentClause
            } else if let member = syntax.as(MemberTypeSyntax.self), member.name.text == "Array",
                member.baseType.trimmedDescription == "Swift"
            {
                clause = member.genericArgumentClause
            } else {
                return nil
            }
            guard let clause, clause.arguments.count == 1 else { return nil }
            return clause.arguments.first?.argument.trimmedDescription
        }
    }
#endif
