#if Macro
    import SwiftSyntaxMacros

    extension MacroExpansionErrorMessage {
        init(macro: String, problem: String) {
            self.init("@\(macro) \(problem)")
        }
    }
#endif
