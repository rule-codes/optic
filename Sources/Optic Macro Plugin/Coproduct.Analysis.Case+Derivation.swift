#if Macro
    import Coproduct_Syntax
    import SwiftSyntax

    extension Coproduct.Analysis.Case {
        var isUnavailable: Bool {
            guard let declaration = element.parent?.parent?.as(EnumCaseDeclSyntax.self) else { return false }
            return Attribute.isUnavailable(declaration.attributes)
        }
    }
#endif
