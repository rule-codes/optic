#if Macro
    import Algebra_Shape_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let lensMacros: [String: MacroSpec] = [
        "Lenses": MacroSpec(type: Optic_Macro_Plugin::Lens.Macro.self)
    ]

    @Test
    func `lens derivation diagnoses a custom initializer`() {
        assertMacroExpansion(
            """
            @Lenses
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
                        "@Lenses requires the synthesized memberwise initializer; structs with custom initializers must define their derivation explicitly.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: lensMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `lens derivation diagnoses an inferred stored property type`() {
        assertMacroExpansion(
            """
            @Lenses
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
                    message: "@Lenses requires stored property `count` to have an explicit type annotation.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: lensMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `lens derivation diagnoses initialized constant storage`() {
        assertMacroExpansion(
            """
            @Lenses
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
                        "@Lenses does not support initialized constant `number` because it is not a memberwise initializer parameter.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: lensMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    private func typeChanging(_ source: DeclSyntax) -> Bool {
        Optic_Macro_Plugin::Lens.Derivation.expansion(
            Algebra.Shape.Syntax.Properties(source.cast(StructDeclSyntax.self), memberwise: .required)
        )
        .map(\.description)
        .joined()
        .contains("to _:")
    }

    @Test
    func `a type-changing lens needs one generic parameter and no where clause`() {
        #expect(typeChanging("struct Box<Value> { var value: Value }"))
        #expect(!typeChanging("struct Pair<First, Second> { var first: First; var second: Second }"))
        #expect(!typeChanging("struct Box<Value> where Value: Equatable { var value: Value }"))
    }

    @Test
    func `a type-changing lens needs a member whose type is the parameter or an array of it`() {
        #expect(typeChanging("struct Box<Value> { var values: [Value] }"))
        #expect(!typeChanging("struct Box<Value> { var value: Value? }"))
    }

    @Test
    func `a type-changing lens needs no other member to mention the parameter`() {
        #expect(typeChanging("struct Box<Value> { var value: Value; var label: String }"))
        #expect(!typeChanging("struct Box<Value> { var value: Value; var backup: [Value] }"))
    }

    @Test
    func `a type-changing lens accepts a parameter constrained to Sendable and no other constraint`() {
        #expect(typeChanging("struct Box<Value: Sendable> { var value: Value }"))
        #expect(!typeChanging("struct Box<Value: Equatable> { var value: Value }"))
    }
#endif
