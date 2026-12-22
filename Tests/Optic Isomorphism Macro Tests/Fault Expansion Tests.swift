#if Macro
    import Algebra_Shape_Syntax
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import Testing

    @testable import Optic_Macro_Plugin

    @Test
    func `the memberwise isomorphism is no wider than the narrowest property`() {
        let source: DeclSyntax = "public struct Account { public var name: Int; public private(set) var balance: Int }"
        let expansion = Optic_Macro_Plugin::Isomorphism.Derivation.expansion(
            Algebra.Shape.Syntax.Properties(source.cast(StructDeclSyntax.self), memberwise: .required)
        ).map(\.description).joined()

        #expect(expansion.contains("fileprivate var memberwise:"))
    }
#endif
