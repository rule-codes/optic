#if Macro
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let foldFaultMacros: [String: MacroSpec] = [
        "Folds": MacroSpec(type: Optic_Macro_Plugin::Fold.Macro.self)
    ]

    @Test
    func `fold derivation diagnoses two cases of one name`() {
        assertMacroExpansion(
            """
            @Folds
            enum E {
                case a(x: Int), a(y: String)
            }
            """,
            expandedSource: """
                enum E {
                    case a(x: Int), a(y: String)
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Folds does not support two cases named `a`.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: foldFaultMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }
#endif
