#if Macro
    import Coproduct_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder

    extension Case {
        enum Derivation {}
    }

    extension Case.Derivation {
        static func expansion(
            of declaration: EnumDeclSyntax
        ) -> [DeclSyntax] {
            expansion(Coproduct.Analysis(declaration))
        }

        static func expansion(_ analysis: Coproduct.Analysis) -> [DeclSyntax] {
            let access = analysis.access.map { "\($0.name.text) " } ?? ""
            let whole = analysis.whole.trimmedDescription
            let members = analysis.cases.map { coproductCase in
                let name = coproductCase.name.text
                let payload = coproductCase.parameters.isEmpty ? "Void" : coproductCase.payload.trimmedDescription
                return coproductCase.conditional(
                    """
                    \(access)var \(name): Optic<\(whole), \(whole), \(payload), \(payload)>.Case {
                        .init(prism: \(whole).prisms.\(name), fold: \(whole).folds.\(name))
                    }
                    """
                )
            }.joined(separator: "\n")

            return [
                """
                \(raw: access)struct Cases {
                    \(raw: members)
                }

                \(raw: access)static var cases: Cases {
                    Cases()
                }
                """
            ]
        }
    }
#endif
