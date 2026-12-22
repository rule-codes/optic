#if Macro
    import Algebra_Shape_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let isomorphismMacros: [String: MacroSpec] = [
        "Isomorphism": MacroSpec(type: Optic_Macro_Plugin::Isomorphism.Macro.self)
    ]

    @Test
    func `isomorphism derivation diagnoses a custom initializer`() {
        assertMacroExpansion(
            """
            @Isomorphism
            struct User {
                var name: String

                init(name: String) {
                    self.name = name.trimmingCharacters(in: .whitespaces)
                }
            }
            """,
            expandedSource: """
                struct User {
                    var name: String

                    init(name: String) {
                        self.name = name.trimmingCharacters(in: .whitespaces)
                    }
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Isomorphism requires the synthesized memberwise initializer; structs with custom initializers must define their derivation explicitly.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: isomorphismMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `isomorphism derivation diagnoses an inferred stored property type`() {
        assertMacroExpansion(
            """
            @Isomorphism
            struct Counter {
                var count = 0
            }
            """,
            expandedSource: """
                struct Counter {
                    var count = 0
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Isomorphism requires stored property `count` to have an explicit type annotation.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: isomorphismMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `isomorphism derivation diagnoses initialized constant storage`() {
        assertMacroExpansion(
            """
            @Isomorphism
            struct Version {
                let number: Int = 1
            }
            """,
            expandedSource: """
                struct Version {
                    let number: Int = 1
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@Isomorphism does not support initialized constant `number` because it is not a memberwise initializer parameter.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: isomorphismMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    private func typeChanging(_ source: DeclSyntax) -> Bool {
        Optic_Macro_Plugin::Isomorphism.Derivation.expansion(
            Algebra.Shape.Syntax.Properties(source.cast(StructDeclSyntax.self), memberwise: .required)
        )
        .map(\.description)
        .joined()
        .contains("to _:")
    }

    @Test
    func `a type-changing isomorphism needs an unconstrained parameter that one property has exactly`() {
        #expect(typeChanging("struct Box<Value> { var value: Value; var label: String }"))
        #expect(!typeChanging("struct Box<Value: Sendable> { var value: Value }"))
        #expect(!typeChanging("struct Box<Value> { var values: [Value] }"))
        #expect(!typeChanging("struct Box<Value> { var value: Value; var backup: [Value] }"))
    }
#endif
