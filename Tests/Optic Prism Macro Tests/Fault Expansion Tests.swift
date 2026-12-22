#if Macro
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let prismFaultMacros: [String: MacroSpec] = [
        "Prisms": MacroSpec(type: Optic_Macro_Plugin::Prism.Macro.self)
    ]

    @Test
    func `prism derivation diagnoses two cases of one name`() {
        assertMacroExpansion(
            """
            @Prisms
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
                        "@Prisms does not support two cases named `a`.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: prismFaultMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `prism derivation diagnoses a case named prisms`() {
        assertMacroExpansion(
            """
            @Prisms
            enum E {
                case prisms, other
            }
            """,
            expandedSource: """
                enum E {
                    case prisms, other
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Prisms cannot derive a case named `prisms`, which it declares itself.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: prismFaultMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }
#endif
