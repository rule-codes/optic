#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Testing

    @testable import Optic_Macro_Plugin

    private func derived(_ source: DeclSyntax) -> String {
        Optic_Macro_Plugin::Traversal.Derivation.expansion(of: source.cast(StructDeclSyntax.self))
            .map(\.description)
            .joined()
    }

    @Test
    func `traversal derivation rejects a custom initializer, an inferred type and an initialized constant`() {
        #expect(derived("@Lenses struct User { var names: [String]; init() { names = [] } }").contains("#error"))
        #expect(derived("@Lenses struct Counter { var counts = [0] }").contains("#error"))
        #expect(derived("@Lenses struct Version { let numbers: [Int] = [1] }").contains("#error"))
        #expect(!derived("@Lenses struct Inventory { var values: [Int] }").contains("#error"))
    }

    @Test
    func `traversal derivation requires lenses and derives members for array properties only`() {
        #expect(derived("struct Inventory { var values: [Int] }").contains("#error(\"@Traversals requires @Lenses"))
        let expansion = derived("@Lenses struct Inventory { var values: [Int]; var label: String }")
        #expect(expansion.contains("var values:"))
        #expect(!expansion.contains("var label:"))
    }

    @Test
    func `a type-changing traversal needs an array of a lone parameter that no other member mentions`() {
        #expect(derived("@Lenses struct Inventory<Value: Sendable> { var values: [Value]; var label: String }").contains("to _:"))
        #expect(!derived("@Lenses struct Inventory<Value> { var values: [Value]; var spare: Value }").contains("to _:"))
        #expect(!derived("@Lenses struct Inventory<Value: Equatable> { var values: [Value] }").contains("to _:"))
    }

    @Test
    func `a traversal is derived for an array spelled by name`() {
        let expansion = Optic_Macro_Plugin::Traversal.Derivation.expansion(
            of: DeclSyntax("@Lenses struct S { var values: Array<Int> }").cast(StructDeclSyntax.self)
        ).map(\.description).joined()

        #expect(expansion.contains("var values:"))
    }
#endif
