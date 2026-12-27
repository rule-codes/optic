#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder

    extension TypeSyntax {
        init(source: String) {
            self.init(stringLiteral: source)
        }
    }
#endif
