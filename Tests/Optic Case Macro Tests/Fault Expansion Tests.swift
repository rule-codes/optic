#if Macro
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let caseFaultMacros: [String: MacroSpec] = [
        "Cases": MacroSpec(type: Optic_Macro_Plugin::Case.Macro.self)
    ]

    @Test
    func `case derivation diagnoses a missing prisms derivation`() {
        assertMacroExpansion(
            """
            @Cases
            enum E {
                case a(Int)
            }
            """,
            expandedSource: """
                enum E {
                    case a(Int)
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Cases requires @Prisms on the same enum, or a `prisms` declared in it.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: caseFaultMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }
#endif
