#if Macro
    import SwiftCompilerPlugin
    import SwiftSyntaxMacros

    @main
    struct Plugin: CompilerPlugin {
        let providingMacros: [any SwiftSyntaxMacros.Macro.Type] = [
            Case.Macro.self,
            Field.Macro.self,
            Fold.Macro.self,
            Isomorphism.Macro.self,
            Lens.Macro.self,
            Prism.Macro.self,
            Traversal.Macro.self,
        ]
    }
#else
    @main
    enum Plugin {}

    extension Plugin {
        static func main() {}
    }
#endif
