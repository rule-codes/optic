#if Macro
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let fieldFaultMacros: [String: MacroSpec] = [
        "Fields": MacroSpec(type: Optic_Macro_Plugin::Field.Macro.self)
    ]

    @Test
    func `field derivation diagnoses a pattern that binds several names`() {
        assertMacroExpansion(
            """
            @Fields
            struct S {
                var (a, b): (Int, Int) = (1, 2)
            }
            """,
            expandedSource: """
                struct S {
                    var (a, b): (Int, Int) = (1, 2)
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Fields requires each stored instance property to use a simple identifier pattern.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: fieldFaultMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `field derivation diagnoses a noncopyable struct`() {
        assertMacroExpansion(
            """
            @Fields
            struct S: ~Copyable {
                var a: Int
            }
            """,
            expandedSource: """
                struct S: ~Copyable {
                    var a: Int
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Fields does not support a noncopyable struct.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: fieldFaultMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }
#endif
