#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Algebra_Shape_Macro_Support

    extension Isomorphism {
        enum Derivation {}
    }

    extension Isomorphism.Derivation {
        static func expansion(of structure: StructDeclSyntax) -> [DeclSyntax] {
            expansion(Algebra.Shape.Syntax.Properties(structure, memberwise: .required))
        }

        static func expansion(_ analysis: Algebra.Shape.Syntax.Properties) -> [DeclSyntax] {
            do throws(Algebra.Shape.Failure) {
                let structure = analysis.declaration
                let whole = structure.name.text
                let fields = analysis.fields.map { (name: $0.name, type: $0.type.trimmedDescription) }

                let record = try Algebra.Shape.Syntax.Record(fields.map { .init($0.name, type: $0.type) })
                let part = record.spelling
                let forward = record.projecting("$0").expression
                let backward = try record.constructing(whole, from: record.unpacking("$0"))

                let access =
                    structure.modifiers
                    .first(where: { ["public", "package"].contains($0.name.text) })
                    .map { "\($0.name.text) " } ?? ""
                var members: [String] = [
                    """
                    /// The exact stored-property/memberwise representation.
                    ///
                    /// This is derived only when construction uses Swift's synthesized
                    /// memberwise initializer. Construction and projection therefore
                    /// use the same stored instance properties in declaration order.
                    \(access)var memberwise: Optic<\(whole), \(whole), \(part), \(part)>.Isomorphism {
                        .init(
                            forward: { \(forward) },
                            backward: { \(backward) }
                        )
                    }
                    """
                ]

                if let parameter = structure.genericParameterClause?.parameters.first?.name.text,
                    structure.genericParameterClause?.parameters.count == 1,
                    structure.genericParameterClause?.parameters.first?.trimmedDescription == parameter,
                    structure.genericWhereClause == nil,
                    fields.allSatisfy({ field in
                        field.type == parameter || !references(parameter, in: field.type)
                    }),
                    fields.contains(where: { $0.type == parameter })
                {
                    let replacement = "Replacement"
                    let target = "\(whole)<\(replacement)>"
                    let source = "\(whole)<\(parameter)>"
                    let replacementRecord = try Algebra.Shape.Syntax.Record(
                        fields.map {
                            .init($0.name, type: $0.type == parameter ? replacement : $0.type)
                        }
                    )
                    let replacementPart = replacementRecord.spelling
                    let reconstruction = try replacementRecord.constructing(target, from: replacementRecord.unpacking("$0"))

                    members.append(
                        """
                        /// The type-changing stored-property/memberwise representation.
                        ///
                        /// This belongs to the family formed by replacing the sole bare
                        /// generic parameter in the synthesized memberwise initializer.
                        \(access)func memberwise<\(replacement)>(
                            to _: \(replacement).Type
                        ) -> Optic<
                            \(source),
                            \(target),
                            \(part),
                            \(replacementPart)
                        >.Isomorphism {
                            .init(
                                forward: { \(forward) },
                                backward: { \(reconstruction) }
                            )
                        }
                        """
                    )
                }

                let properties = members.joined(separator: "\n\n")
                return [
                    """
                    \(raw: access)struct Isomorphisms {
                        \(raw: properties)
                    }

                    \(raw: access)static var isomorphisms: Isomorphisms {
                        Isomorphisms()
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
