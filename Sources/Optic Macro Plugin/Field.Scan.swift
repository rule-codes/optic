#if Macro
    import SwiftSyntax

    extension Field {
        struct Scan {
            let structure: StructDeclSyntax
            let access: Access
            var members: [Swift::String] = []
            var identities: [Swift::String] = []
            var names: [Swift::String] = []
            var position = 0
            var clauses = 0
            var deprecated = false
        }
    }

    extension Field.Scan {
        private var whole: Swift::String { structure.name.text }

        mutating func visit(_ items: MemberBlockItemListSyntax, clause: Swift::Int?) {
            var index = 0
            for member in items {
                if let conditional = member.decl.as(IfConfigDeclSyntax.self) {
                    visit(conditional)
                    continue
                }
                guard let variable = member.decl.as(VariableDeclSyntax.self), Field.Derivation.stored(variable)
                else { continue }
                for binding in variable.bindings {
                    guard let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
                    else { continue }
                    let positions: Swift::String
                    if let clause {
                        positions = "[\(-(clause + 1)), \(index)]"
                        index += 1
                    } else {
                        positions = "[\(position)]"
                        position += 1
                    }
                    let type = binding.typeAnnotation.map { Spelling.type($0.type, whole: whole) }
                    let concealed = Spelling.concealed(in: structure.memberBlock.members)
                    guard variable.bindingSpecifier.tokenKind == .keyword(.var),
                        !Attribute.isWrapped(variable, in: structure),
                        !Attribute.isUnavailable(variable.attributes),
                        type.map({ !Spelling.mentions($0, any: concealed) }) ?? true
                    else { continue }
                    identities.append(
                        "if keyPath == \\\(whole).\(name) as Swift::AnyKeyPath { return .init(positions: \(positions)) }"
                    )
                    names.append("if keyPath == \\\(whole).\(name) as Swift::AnyKeyPath { return \"\(name.filter { $0 != "`" })\" }")
                    let member = Access(setterOf: variable.modifiers).prefix(within: access)
                    let available = variable.attributes
                        .compactMap { $0.as(AttributeSyntax.self) }
                        .filter { $0.attributeName.trimmedDescription == "available" }
                        .map { "\($0.trimmedDescription) " }
                        .joined()
                    deprecated = deprecated || available.contains("deprecated")
                    members.append(
                        "\(available)\(member)let \(name) = Optic.Field(identity: .init(positions: \(positions)), "
                            + "get: { (whole: \(whole)) in whole.\(name) }, "
                            + "modify: { (whole: inout \(whole), transform) in transform(&whole.\(name)) })"
                    )
                }
            }
        }

        private mutating func visit(_ conditional: IfConfigDeclSyntax) {
            for clause in conditional.clauses {
                let number = clauses
                clauses += 1
                let condition = clause.condition.map { " \($0.trimmedDescription)" } ?? ""
                let header = "\(clause.poundKeyword.text)\(condition)"
                var inner = self
                inner.members = []
                inner.identities = []
                inner.names = []
                if case .decls(let declarations)? = clause.elements {
                    inner.visit(declarations, clause: number)
                }
                clauses = inner.clauses
                deprecated = inner.deprecated
                members += [header] + inner.members
                identities += [header] + inner.identities
                names += [header] + inner.names
            }
            members.append("#endif")
            identities.append("#endif")
            names.append("#endif")
        }
    }
#endif
