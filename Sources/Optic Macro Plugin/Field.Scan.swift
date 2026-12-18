#if Macro
    import SwiftSyntax

    extension Field {
        struct Scan {
            let whole: Swift::String
            let access: Swift::String
            var members: [Swift::String] = []
            var identities: [Swift::String] = []
            var names: [Swift::String] = []
            var position = 0
            var clauses = 0
        }
    }

    extension Field.Scan {
        init(whole: Swift::String, access: Swift::String) {
            self.whole = whole
            self.access = access
        }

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
                    guard variable.bindingSpecifier.tokenKind == .keyword(.var), variable.attributes.isEmpty
                    else { continue }
                    identities.append(
                        "if keyPath == \\\(whole).\(name) as Swift::AnyKeyPath { return .init(positions: \(positions)) }"
                    )
                    names.append("if keyPath == \\\(whole).\(name) as Swift::AnyKeyPath { return \"\(name)\" }")
                    members.append(
                        "\(access)let \(name) = Optic.Field(identity: .init(positions: \(positions)), "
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
