#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Algebra_Shape_Syntax

    extension Lens {
        enum Derivation {}
    }

    extension Lens.Derivation {
        static func expansion(_ analysis: Algebra.Shape.Syntax.Properties) -> [DeclSyntax] {
            do throws(Algebra.Shape.Failure) {
                let structure = analysis.declaration
                let whole = structure.name.text
                let type = Access(type: structure.modifiers)
                let access = type.prefix
                let isolation = Attribute.globalActor(of: structure).map { "\($0) " } ?? ""
                let generic = structure.genericParameterClause?.parameters.first
                let constraint = generic?.inheritedType?.trimmedDescription
                let parameter =
                    structure.genericParameterClause?.parameters.count == 1
                        && structure.genericWhereClause == nil && (constraint == nil || constraint == "Sendable")
                    ? generic?.name.text : nil
                let replacementConstraint = constraint == "Sendable" ? ": Sendable" : ""
                let fields = analysis.fields.map {
                    (name: $0.name, type: Spelling.type($0.type, whole: whole), declaration: $0.declaration)
                }
                let dependent = Spelling.dependent(whole, members: structure.memberBlock.members)
                let concealed = Spelling.concealed(in: structure.memberBlock.members)
                let referencing = Set(
                    fields.filter { field in
                        parameter.map {
                            references($0, in: field.type) || Spelling.mentions(field.type, any: dependent)
                        } ?? false
                    }.map(\.name)
                )
                let replacement = Spelling.replacement(avoiding: [whole, parameter ?? ""])
                let copies =
                    fields.contains { Attribute.isWrapped($0.declaration, in: structure) }
                    && !suppressesCopyable(structure)

                let record = try Algebra.Shape.Syntax.Record(
                    fields.map { .init($0.name, type: $0.type, label: label($0.name)) }
                )
                let wholeValue = record.projecting("whole")
                let input = Algebra.Shape.Syntax.Interpretation.Product.product([wholeValue, .value("part")])
                let properties = try fields.filter { !Spelling.mentions($0.type, any: concealed) }
                    .map { selected throws(Algebra.Shape.Failure) in
                        let lens = try Algebra.Shape.Lens.coordinate(selected.name, in: record.algebra)
                        let focus = try wholeValue.applying(lens.get).expression
                        var reconstruction = try record.constructing(whole, from: input.applying(lens.put))
                        if copies, selected.declaration.bindingSpecifier.tokenKind == .keyword(.var) {
                            reconstruction = "var result = whole\nresult.\(selected.name) = part\nreturn result"
                        }
                        let member = Access(setterOf: selected.declaration.modifiers).prefix(within: type)
                        var declarations = """
                            \(member)var \(selected.name): Optic<\(whole), \(whole), \(selected.type), \(selected.type)>.Lens {
                                .init(decompose: { whole in
                                    (
                                        focus: \(focus),
                                        reconstruct: { part in \(reconstruction) }
                                    )
                                })
                            }
                            """

                        if let parameter,
                            selected.type == parameter || selected.type == "[\(parameter)]",
                            referencing.subtracting([selected.name]).isEmpty
                        {
                            let target = "\(whole)<\(replacement)>"
                            let focused = selected.type == parameter ? replacement : "[\(replacement)]"
                            let changed = try Algebra.Shape.Lens.coordinate(
                                selected.name,
                                in: record.algebra,
                                replacingWith: .atom(.init(focused, scope: ["Swift"]))
                            )
                            let transformed = try record.constructing(target, from: input.applying(changed.put))
                            declarations += """

                                \(member)func \(selected.name)<\(replacement)\(replacementConstraint)>(
                                    to _: \(replacement).Type
                                ) -> Optic<
                                    \(whole)<\(parameter)>,
                                    \(target),
                                    \(selected.type),
                                    \(focused)
                                >.Lens {
                                    .init(decompose: { whole in
                                        (
                                            focus: \(focus),
                                            reconstruct: { part in \(transformed) }
                                        )
                                    })
                                }
                                """
                        }
                        return declarations
                    }.joined(separator: "\n")

                return [
                    """
                    \(raw: isolation)\(raw: access)struct Lenses {
                        \(raw: Spelling.unescapingLabels(properties))
                    }

                    \(raw: isolation)\(raw: access)static var lenses: Lenses {
                        Lenses()
                    }
                    """
                ]
            } catch {
                return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: String(describing: error))))")]
            }
        }

        private static func label(_ name: String) -> String {
            ["`inout`", "`var`", "`let`"].contains(name) ? name : name.filter { $0 != "`" }
        }

        private static func suppressesCopyable(_ structure: StructDeclSyntax) -> Bool {
            structure.inheritanceClause?.inheritedTypes.contains { $0.type.trimmedDescription == "~Copyable" } ?? false
        }

        private static func references(_ name: String, in type: String) -> Bool {
            !Algebra.Shape.Syntax.Expression.references(in: TypeSyntax(stringLiteral: type), parameters: [name]).isEmpty
        }
    }
#endif
