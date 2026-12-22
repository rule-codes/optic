#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Algebra_Shape_Syntax

    extension Isomorphism {
        enum Derivation {}
    }

    extension Isomorphism.Derivation {
        static func expansion(_ analysis: Algebra.Shape.Syntax.Properties) -> [DeclSyntax] {
            do throws(Algebra.Shape.Failure) {
                let structure = analysis.declaration
                let whole = structure.name.text
                let fields = analysis.fields.map {
                    (name: $0.name, type: Spelling.type($0.type, whole: whole), declaration: $0.declaration)
                }
                let dependent = Spelling.dependent(whole, members: structure.memberBlock.members)
                let concealed = Spelling.concealed(in: structure.memberBlock.members)
                let isolation = Attribute.globalActor(of: structure).map { "\($0) " } ?? ""

                let record = try Algebra.Shape.Syntax.Record(
                    fields.map { .init($0.name, type: $0.type, label: $0.name.filter { $0 != "`" }) }
                )
                let part = record.spelling
                let ignoring = fields.isEmpty ? "_ in " : ""
                let forward = ignoring + record.projecting("$0").expression
                let backward = ignoring + (try record.constructing(whole, from: record.unpacking("$0")))

                let type = Access(type: structure.modifiers)
                let access = type.prefix
                let narrowest = fields.map { Access(setterOf: $0.declaration.modifiers) }.reduce(type, min)
                let member = narrowest.prefix(within: type)
                let isConcealed = fields.contains { Spelling.mentions($0.type, any: concealed) }
                var members: [String] = [
                    """
                    /// The exact stored-property/memberwise representation.
                    ///
                    /// This is derived only when construction uses Swift's synthesized
                    /// memberwise initializer. Construction and projection therefore
                    /// use the same stored instance properties in declaration order.
                    \(member)var memberwise: Optic<\(whole), \(whole), \(part), \(part)>.Isomorphism {
                        .init(
                            forward: { \(forward) },
                            backward: { \(backward) }
                        )
                    }
                    """
                ]
                if isConcealed { members = [] }

                if !isConcealed, let parameter = structure.genericParameterClause?.parameters.first?.name.text,
                    structure.genericParameterClause?.parameters.count == 1,
                    structure.genericParameterClause?.parameters.first?.trimmedDescription == parameter,
                    structure.genericWhereClause == nil,
                    fields.allSatisfy({ field in
                        field.type == parameter
                            || (!references(parameter, in: field.type) && !Spelling.mentions(field.type, any: dependent))
                    }),
                    fields.contains(where: { $0.type == parameter })
                {
                    let replacement = Spelling.replacement(avoiding: [whole, parameter])
                    let target = "\(whole)<\(replacement)>"
                    let source = "\(whole)<\(parameter)>"
                    let replacementRecord = try Algebra.Shape.Syntax.Record(
                        fields.map {
                            .init(
                                $0.name,
                                type: $0.type == parameter ? replacement : $0.type,
                                label: $0.name.filter { $0 != "`" }
                            )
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
                        \(member)func memberwise<\(replacement)>(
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
                    \(raw: isolation)\(raw: access)struct Isomorphisms {
                        \(raw: properties)
                    }

                    \(raw: isolation)\(raw: access)static var isomorphisms: Isomorphisms {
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
