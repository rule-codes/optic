#if Macro
    import Algebra_Shape_Syntax
    import SwiftSyntax

    enum Spelling {}

    extension Spelling {
        static func type(_ type: TypeSyntax, whole: String) -> String {
            final class Rewriter: SyntaxRewriter {
                let whole: String
                init(_ whole: String) {
                    self.whole = whole
                    super.init()
                }
                override func visit(_ node: IdentifierTypeSyntax) -> TypeSyntax {
                    guard node.name.tokenKind == .keyword(.Self) else { return super.visit(node) }
                    return TypeSyntax(node.with(\.name, .identifier(whole, leadingTrivia: node.name.leadingTrivia)))
                }
                override func visit(_ node: ImplicitlyUnwrappedOptionalTypeSyntax) -> TypeSyntax {
                    TypeSyntax(OptionalTypeSyntax(wrappedType: visit(node.wrappedType)))
                }
            }
            return Rewriter(whole).rewrite(Syntax(type)).trimmedDescription
        }

        static func dependent(_ name: String, members: MemberBlockItemListSyntax) -> Set<String> {
            var names: Set<String> = [name]
            for member in members {
                if let condition = member.decl.as(IfConfigDeclSyntax.self) {
                    for clause in condition.clauses {
                        if case .decls(let nested) = clause.elements {
                            names.formUnion(dependent(name, members: nested))
                        }
                    }
                } else if let alias = member.decl.as(TypeAliasDeclSyntax.self) {
                    names.insert(alias.name.text)
                } else if member.decl.asProtocol((any DeclGroupSyntax).self) != nil,
                    let nested = member.decl.asProtocol((any NamedDeclSyntax).self)
                {
                    names.insert(nested.name.text)
                }
            }
            return names
        }

        static func mentions(_ type: String, any names: Set<String>) -> Bool {
            TypeSyntax(source: type).tokens(viewMode: .sourceAccurate).contains { names.contains($0.text) }
        }

        static func references(_ parameter: String, in type: String) -> Bool {
            !Algebra.Shape.Syntax.Expression.references(in: TypeSyntax(source: type), parameters: [parameter]).isEmpty
        }

        static func concealed(in members: MemberBlockItemListSyntax) -> Set<String> {
            Set(
                members.compactMap { member in
                    guard let nested = member.decl.asProtocol((any NamedDeclSyntax).self),
                        let modified = member.decl.asProtocol((any WithModifiersSyntax).self),
                        modified.modifiers.contains(where: { $0.name.text == "private" && $0.detail == nil })
                    else { return nil }
                    return nested.name.text
                }
            )
        }

        static func replacement(avoiding names: [String]) -> String {
            let taken = Set(names)
            var name = "Replacement"
            while taken.contains(name) { name += "_" }
            return name
        }

        static func unescapingLabels(_ source: String) -> String {
            var rest = Substring(source)
            var output = ""
            var preceding: Character?
            while let open = rest.firstIndex(of: "`") {
                let quoted = rest[open...].dropFirst()
                guard let close = quoted.firstIndex(of: "`") else { break }
                let name = quoted[..<close]
                let head = rest[..<open]
                output += head
                preceding = head.last { !$0.isWhitespace } ?? preceding
                rest = quoted[close...].dropFirst()
                let isLabel = (preceding == "(" || preceding == ",") && rest.first == ":"
                let spelled = isLabel && !["inout", "var", "let"].contains(name) ? String(name) : "`\(name)`"
                output += spelled
                preceding = spelled.last { !$0.isWhitespace } ?? preceding
            }
            return output + rest
        }
    }
#endif
