#if Macro
    import SwiftSyntax

    extension DeclGroupSyntax where Self: WithModifiersSyntax {
        func publicized(by context: [Syntax]) -> Self {
            guard !modifiers.contains(where: { $0.detail == nil && Access($0.name.text) != nil }),
                let enclosing = context.first?.as(ExtensionDeclSyntax.self),
                let access = enclosing.modifiers.first(where: { ["public", "package"].contains($0.name.text) })
            else { return self }
            var copy = self
            copy.modifiers = modifiers + [access.with(\.leadingTrivia, []).with(\.trailingTrivia, .space)]
            return copy
        }

        func isUnreachable(in context: [Syntax]) -> Bool {
            let chain: [any WithModifiersSyntax] =
                [self] + context.compactMap { $0.asProtocol((any WithModifiersSyntax).self) }
            return chain.dropLast().contains { declaration in
                declaration.modifiers.contains { $0.name.text == "private" && $0.detail == nil }
            }
        }
    }
#endif
