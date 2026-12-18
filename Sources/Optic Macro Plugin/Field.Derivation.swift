#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder

    extension Field {
        enum Derivation {}
    }

    extension Field.Derivation {
        static func extensions(
            of type: some TypeSyntaxProtocol,
            declaredBy structure: StructDeclSyntax
        ) -> [ExtensionDeclSyntax] {
            let conformance = isolation(of: structure).map { "\($0) __OpticFieldAccessible" } ?? "__OpticFieldAccessible"
            let declaration: DeclSyntax = """
                extension \(type.trimmed): \(raw: conformance) {}
                """
            return declaration.as(ExtensionDeclSyntax.self).map { [$0] } ?? []
        }

        static func expansion(of structure: StructDeclSyntax) -> [DeclSyntax] {
            let whole = structure.name.text
            let access =
                structure.modifiers
                .first(where: { ["public", "package"].contains($0.name.text) })
                .map { "\($0.name.text) " } ?? ""
            var scan = Field.Scan(whole: whole, access: access)
            scan.visit(structure.memberBlock.members, clause: nil)
            let members = scan.members
            let identities = scan.identities
            let names = scan.names
            let initializer = access.isEmpty ? "" : "\n\(access)init() {}"
            let isolated = isolation(of: structure).map { "\($0) " } ?? ""
            return [
                """
                \(raw: isolated)\(raw: access)struct Fields {
                    \(raw: members.joined(separator: "\n"))\(raw: initializer)
                }
                """,
                """
                \(raw: isolated)\(raw: access)static var fields: Fields {
                    Fields()
                }
                """,
                """
                #if !hasFeature(Embedded)
                \(raw: isolated)\(raw: access)static func __fieldIdentity(of keyPath: Swift::AnyKeyPath) -> __OpticFieldIdentity? {
                    \(raw: (identities + ["return nil"]).joined(separator: "\n"))
                }
                \(raw: isolated)\(raw: access)static func __fieldName(of keyPath: Swift::AnyKeyPath) -> Swift::String? {
                    \(raw: (names + ["return nil"]).joined(separator: "\n"))
                }
                #endif
                """,
            ]
        }

        private static func isolation(of structure: StructDeclSyntax) -> Swift::String? {
            structure.attributes
                .compactMap { $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription }
                .first { $0.hasSuffix("Actor") }
                .map { "@\($0)" }
        }

        static func stored(_ variable: VariableDeclSyntax) -> Swift::Bool {
            guard !variable.modifiers.contains(where: { ["static", "class", "lazy"].contains($0.name.text) })
            else { return false }
            return variable.bindings.allSatisfy { binding in
                guard let accessors = binding.accessorBlock else { return true }
                guard case .accessors(let list) = accessors.accessors else { return false }
                return list.allSatisfy { ["willSet", "didSet"].contains($0.accessorSpecifier.text) }
            }
        }
    }
#endif
