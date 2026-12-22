#if Macro
    import Algebra_Shape_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Testing

    @testable import Optic_Macro_Plugin

    private func lenses(_ source: DeclSyntax) -> String {
        Optic_Macro_Plugin::Lens.Derivation.expansion(
            Algebra.Shape.Syntax.Properties(source.cast(StructDeclSyntax.self), memberwise: .required)
        ).map(\.description).joined()
    }

    @Test
    func `a lens is no wider than the setter of its property`() {
        let expansion = lenses(
            "public struct Account { public var name: Int; public private(set) var balance: Int; var secret: Int }"
        )

        #expect(expansion.contains("public var name:"))
        #expect(expansion.contains("fileprivate var balance:"))
        #expect(expansion.contains("\nvar secret:") || expansion.contains(" var secret:"))
        #expect(!expansion.contains("public var secret:"))
    }
#endif
