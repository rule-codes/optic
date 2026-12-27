#if Macro
    import Coproduct_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder

    extension Prism {
        enum Derivation {}
    }

    extension Prism.Derivation {
        static func extensions(
            of type: some TypeSyntaxProtocol
        ) -> [ExtensionDeclSyntax] {

            let declaration = DeclSyntax(source: "extension \(type.trimmedDescription): nonisolated __OpticPrismAccessible {}")
            return declaration.as(ExtensionDeclSyntax.self).map { [$0] } ?? []
        }

        static func expansion(
            of declaration: EnumDeclSyntax
        ) -> [DeclSyntax] {
            expansion(Coproduct.Analysis(declaration))
        }

        static func expansion(_ analysis: Coproduct.Analysis) -> [DeclSyntax] {
            let access = analysis.access.map { "\($0.name.text) " } ?? ""
            let members = analysis.cases.filter { !$0.isUnavailable }.map {
                $0.conditional(property($0, analysis: analysis, access: access))
            }.joined(separator: "\n")

            return [
                DeclSyntax(
                    source: """
                        \(access)nonisolated struct Prisms {
                            \(Spelling.unescapingLabels(members))
                        }
                        """
                ),
                DeclSyntax(
                    source: """
                        \(access)nonisolated static var prisms: Prisms {
                            Prisms()
                        }
                        """
                ),
            ]
        }

        private static func property(
            _ coproductCase: Coproduct.Analysis.Case,
            analysis: Coproduct.Analysis,
            access: String
        ) -> String {
            let name = coproductCase.name.text
            let whole = analysis.whole.trimmedDescription
            let payload = Spelling.type(coproductCase.payload, whole: whole)

            let embed: String
            switch coproductCase.parameters.count {
            case 0: embed = "{ _ in .\(name) }"

            case 1 where analysis.isSingleCase && !analysis.isCopyableSuppressed:
                embed = "\(whole).\(name)"

            case 1: embed = "{ .\(name)(\(coproductCase.arguments(["$0"]))) }"

            default:
                let binding = analysis.isCopyableSuppressed ? "payload" : "$0"
                let projected = coproductCase.parameters.indices.map { "\(binding).\($0)" }
                let constructor = ".\(name)(\(coproductCase.arguments(projected)))"
                embed =
                    analysis.isCopyableSuppressed
                    ? "{ (payload: consuming \(payload)) in \(constructor) }"
                    : "{ \(constructor) }"
            }
            var declaration = """
                \(access)var \(name): Optic<\(whole), \(whole), \(payload), \(payload)>.Prism {
                    .init(
                        match: { whole in
                            \(matchBody(for: coproductCase, in: analysis, consuming: "whole", rebuildsWhole: true))
                        },
                        embed: \(embed)
                    )
                }
                """
            if let parameter = analysis.generic,
                coproductCase.isDirectReference(to: parameter),
                analysis.cases
                    .filter({ $0.name.text != name })
                    .allSatisfy({ !$0.references(parameter) && !analysis.depends($0) })
            {
                let replacement = Spelling.replacement(avoiding: [whole, parameter.text])
                declaration += """

                    \(access)func \(name)<\(replacement)>(
                        to _: \(replacement).Type
                    ) -> Optic<
                        \(whole)<\(parameter.text)>,
                        \(whole)<\(replacement)>,
                        \(parameter.text),
                        \(replacement)
                    >.Prism {
                        .init(
                            match: { whole in
                                \(matchBody(for: coproductCase, in: analysis, consuming: "whole", rebuildsWhole: false))
                            },
                            embed: { .\(name)(\(coproductCase.arguments(["$0"]))) }
                        )
                    }
                    """
            }
            return declaration
        }

        private static func matchBody(
            for selected: Coproduct.Analysis.Case,
            in analysis: Coproduct.Analysis,
            consuming value: String,
            rebuildsWhole: Bool
        ) -> String {
            if rebuildsWhole, !analysis.isCopyableSuppressed {
                let values = selected.bindings()
                return """
                    if case \(selected.pattern()) = \(value) { return .right(\(selected.expression(values))) }
                    return .left(\(value))
                    """
            }
            let others = analysis.cases.count > 1 ? "\ncase let other: return .left(other)" : ""
            let branches =
                rebuildsWhole
                ? selected.conditional(matchingBranch(selected)) + others
                : analysis.cases.map { coproductCase in
                    coproductCase.conditional(
                        coproductCase.name.text == selected.name.text
                            ? matchingBranch(coproductCase)
                            : unmatchedBranch(coproductCase)
                    )
                }.joined(separator: "\n")
            let switchValue =
                analysis.isCopyableSuppressed
                ? "consume \(value)"
                : value
            return """
                switch \(switchValue) {
                \(branches)
                }
                """
        }

        private static func matchingBranch(
            _ coproductCase: Coproduct.Analysis.Case
        ) -> String {
            let values = coproductCase.bindings()
            return "case \(coproductCase.pattern()): return .right(\(coproductCase.expression(values)))"
        }

        private static func unmatchedBranch(
            _ coproductCase: Coproduct.Analysis.Case
        ) -> String {
            let name = coproductCase.name.text
            guard !coproductCase.parameters.isEmpty else {
                return "case .\(name): return .left(.\(name))"
            }
            let values = coproductCase.bindings()
            return "case \(coproductCase.pattern()): return .left(.\(name)(\(coproductCase.arguments(values))))"
        }
    }
#endif
