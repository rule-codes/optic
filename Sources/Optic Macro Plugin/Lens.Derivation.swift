#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Algebra_Shape_Syntax

    extension Lens {
        enum Derivation {}
    }

    extension Lens.Derivation {
        static func expansion(of structure: StructDeclSyntax) -> [DeclSyntax] {
            expansion(Algebra.Shape.Syntax.Properties(structure, memberwise: .required))
        }

        static func expansion(_ analysis: Algebra.Shape.Syntax.Properties) -> [DeclSyntax] {
            do throws(Algebra.Shape.Failure) {
                let structure = analysis.declaration
                let whole = structure.name.text
                let access =
                    structure.modifiers
                    .first(where: { ["public", "package"].contains($0.name.text) })
                    .map { "\($0.name.text) " } ?? ""
                let generic = structure.genericParameterClause?.parameters.first
                let constraint = generic?.inheritedType?.trimmedDescription
                let parameter =
                    structure.genericParameterClause?.parameters.count == 1
                        && structure.genericWhereClause == nil && (constraint == nil || constraint == "Sendable")
                    ? generic?.name.text : nil
                let replacementConstraint = constraint == "Sendable" ? ": Sendable" : ""
                let fields = analysis.fields.map { (name: $0.name, type: $0.type.trimmedDescription) }
                let referencing = Set(fields.filter { field in parameter.map { references($0, in: field.type) } ?? false }.map(\.name))

                let record = try Algebra.Shape.Syntax.Record(fields.map { .init($0.name, type: $0.type) })
                let wholeValue = record.projecting("whole")
                let input = Algebra.Shape.Syntax.Interpretation.Product.product([wholeValue, .value("part")])
                let properties = try fields.map { selected throws(Algebra.Shape.Failure) in
                    let lens = try Algebra.Shape.Lens.coordinate(selected.name, in: record.algebra)
                    let focus = try wholeValue.applying(lens.get).expression
                    let reconstruction = try record.constructing(whole, from: input.applying(lens.put))
                    var declarations = """
                        \(access)var \(selected.name): Optic<\(whole), \(whole), \(selected.type), \(selected.type)>.Lens {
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
                        let target = "\(whole)<Replacement>"
                        let replacement = selected.type == parameter ? "Replacement" : "[Replacement]"
                        let changed = try Algebra.Shape.Lens.coordinate(
                            selected.name,
                            in: record.algebra,
                            replacingWith: .atom(.init(replacement, scope: ["Swift"]))
                        )
                        let transformed = try record.constructing(target, from: input.applying(changed.put))
                        declarations += """

                            \(access)func \(selected.name)<Replacement\(replacementConstraint)>(
                                to _: Replacement.Type
                            ) -> Optic<
                                \(whole)<\(parameter)>,
                                \(target),
                                \(selected.type),
                                \(replacement)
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
                    \(raw: access)struct Lenses {
                        \(raw: properties)
                    }

                    \(raw: access)static var lenses: Lenses {
                        Lenses()
                    }
                    """
                ]
            } catch {
                return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: String(describing: error))))")]
            }
        }

        private static func references(_ name: String, in type: String) -> Bool {
            !Algebra.Shape.Syntax.Expression.references(in: TypeSyntax(stringLiteral: type), parameters: [name]).isEmpty
        }
    }
#endif
