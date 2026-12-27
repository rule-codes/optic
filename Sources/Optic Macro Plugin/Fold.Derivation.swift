#if Macro
    import Coproduct_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder

    extension Fold {
        enum Derivation {}
    }

    extension Fold.Derivation {
        static func expansion(
            of declaration: EnumDeclSyntax
        ) -> [DeclSyntax] {
            expansion(Coproduct.Analysis(declaration))
        }

        static func expansion(_ analysis: Coproduct.Analysis) -> [DeclSyntax] {
            let access = analysis.access.map { "\($0.name.text) " } ?? ""
            let members = analysis.cases.map {
                $0.conditional(property($0, analysis: analysis, access: access))
            }.joined(separator: "\n")

            return [
                DeclSyntax(
                    source: """
                        \(access)nonisolated struct Folds {
                            \(Spelling.unescapingLabels(members))
                        }

                        \(access)nonisolated static var folds: Folds {
                            Folds()
                        }
                        """
                )
            ]
        }

        private static func property(
            _ coproductCase: Coproduct.Analysis.Case,
            analysis: Coproduct.Analysis,
            access: String
        ) -> String {
            let name = coproductCase.name.text
            let whole = analysis.whole.trimmedDescription
            let payload =
                coproductCase.parameters.isEmpty
                ? "Void"
                : Spelling.type(coproductCase.payload, whole: whole)
            let others = analysis.cases.count > 1 ? "\ndefault: return false" : ""
            let branches = coproductCase.conditional(visitingBranch(coproductCase)) + others
            return """
                \(access)var \(name): Optic<\(whole), \(whole), \(payload), \(payload)>.Fold {
                    .init { whole, visit in
                        switch whole {
                        \(branches)
                        }
                    }
                }
                """
        }

        private static func visitingBranch(_ coproductCase: Coproduct.Analysis.Case) -> String {
            let values = coproductCase.bindings()
            return "case \(coproductCase.pattern()): visit(\(coproductCase.expression(values))); return true"
        }
    }
#endif
