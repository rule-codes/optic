#if Macro
    import Coproduct_Syntax
    import SwiftSyntax

    extension Coproduct.Analysis {
        func problem(member: String) -> String? {
            var seen: Set<String> = []
            for coproductCase in cases {
                let name = coproductCase.name.text
                if name == member {
                    return "cannot derive a case named `\(name)`, which it declares itself."
                }
                if !seen.insert("\(name) \(coproductCase.condition ?? "")").inserted {
                    return "does not support two cases named `\(name)`."
                }
            }
            return nil
        }

        func depends(_ coproductCase: Coproduct.Analysis.Case) -> Bool {
            guard let declaration else { return false }
            let names = Spelling.dependent(declaration.name.text, members: declaration.memberBlock.members)
                .union(["Self"])
            return Spelling.mentions(coproductCase.payload.trimmedDescription, any: names)
        }
    }
#endif
