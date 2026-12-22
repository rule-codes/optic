#if Macro
    import SwiftSyntax

    enum Attribute {}

    extension Attribute {
        static func names(_ attributes: AttributeListSyntax) -> [Swift::String] {
            attributes.compactMap { element in
                element.as(AttributeSyntax.self).flatMap {
                    $0.attributeName.trimmedDescription.split(separator: ".").last.map(Swift::String.init)
                }
            }
        }

        static func globalActor(of structure: StructDeclSyntax) -> Swift::String? {
            let repeated = Set(
                structure.memberBlock.members
                    .compactMap { $0.decl.as(VariableDeclSyntax.self) }
                    .flatMap { names($0.attributes) }
            )
            return structure.attributes
                .compactMap { $0.as(AttributeSyntax.self) }
                .first { attribute in
                    let name = attribute.attributeName.trimmedDescription
                    return attribute.arguments == nil && (name.hasSuffix("Actor") || repeated.contains(name))
                }
                .map { "@\($0.attributeName.trimmedDescription)" }
        }

        static func isWrapped(_ variable: VariableDeclSyntax, in structure: StructDeclSyntax) -> Swift::Bool {
            let actor = globalActor(of: structure)
            return !names(variable.attributes).allSatisfy { name in
                ["available", "usableFromInline", "inlinable", "preconcurrency"].contains(name)
                    || name.hasSuffix("Actor") || actor == "@\(name)"
            }
        }

        static func isUnavailable(_ attributes: AttributeListSyntax) -> Swift::Bool {
            attributes.contains { element in
                guard let attribute = element.as(AttributeSyntax.self),
                    attribute.attributeName.trimmedDescription == "available"
                else { return false }
                return attribute.tokens(viewMode: .sourceAccurate).contains { $0.text == "unavailable" }
            }
        }
    }
#endif
