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
            let conformance = Attribute.globalActor(of: structure).map { "\($0) __OpticFieldAccessible" } ?? "__OpticFieldAccessible"
            let declaration = DeclSyntax(source: "extension \(type.trimmedDescription): \(conformance) {}")
            return declaration.as(ExtensionDeclSyntax.self).map { [$0] } ?? []
        }

        static func expansion(of structure: StructDeclSyntax) -> [DeclSyntax] {
            let type = Access(type: structure.modifiers)
            let access = type.prefix
            var scan = Field.Scan(structure: structure, access: type)
            scan.visit(structure.memberBlock.members, clause: nil)
            let members = scan.members
            let identities = scan.identities
            let names = scan.names
            let initializer = access.isEmpty ? "" : "\n\(access)init() {}"
            let isolated = Attribute.globalActor(of: structure).map { "\($0) " } ?? ""
            let unwarned = scan.deprecated ? "@available(*, deprecated) " : ""
            return [
                DeclSyntax(
                    source: """
                        \(isolated)\(access)struct Fields {
                            \(members.joined(separator: "\n"))\(initializer)
                        }
                        """
                ),
                DeclSyntax(
                    source: """
                        \(isolated)\(access)static var fields: Fields {
                            Fields()
                        }
                        """
                ),
                DeclSyntax(
                    source: """
                        #if !hasFeature(Embedded)
                        \(unwarned)\(isolated)\(access)static func __fieldIdentity(of keyPath: Swift::AnyKeyPath) -> __OpticFieldIdentity? {
                            \((identities + ["return nil"]).joined(separator: "\n"))
                        }
                        \(unwarned)\(isolated)\(access)static func __fieldName(of keyPath: Swift::AnyKeyPath) -> Swift::String? {
                            \((names + ["return nil"]).joined(separator: "\n"))
                        }
                        #endif
                        """
                ),
            ]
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
