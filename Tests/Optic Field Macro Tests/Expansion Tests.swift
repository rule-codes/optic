#if Macro
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacrosGenericTestSupport
    import Testing

    @testable import Optic_Macro_Plugin

    private let fieldMacros: [String: MacroSpec] = [
        "Fields": MacroSpec(type: Optic_Macro_Plugin::Field.Macro.self, conformances: ["__OpticFieldAccessible"])
    ]

    @Test
    func `field derivation numbers stored variables and skips what is not stored`() {
        assertMacroExpansion(
            """
            @Fields
            struct Counter {
                static let format = "v1"
                let id: Int
                var count = 0
                var doubled: Int { count * 2 }
            }
            """,
            expandedSource: """
                struct Counter {
                    static let format = "v1"
                    let id: Int
                    var count = 0
                    var doubled: Int { count * 2 }

                    struct Fields {
                        let count = Optic.Field(identity: .init(positions: [1]), get: { (whole: Counter) in
                                whole.count
                            }, modify: { (whole: inout Counter, transform) in
                                transform(&whole.count)
                            })
                    }

                    static var fields: Fields {
                        Fields()
                    }

                    #if !hasFeature(Embedded)
                    static func __fieldIdentity(of keyPath: Swift::AnyKeyPath) -> __OpticFieldIdentity? {
                        if keyPath == \\Counter.count as Swift::AnyKeyPath {
                            return .init(positions: [1])
                        }
                        return nil
                    }
                    static func __fieldName(of keyPath: Swift::AnyKeyPath) -> Swift::String? {
                        if keyPath == \\Counter.count as Swift::AnyKeyPath {
                            return "count"
                        }
                        return nil
                    }
                    #endif
                }

                extension Counter: __OpticFieldAccessible {
                }
                """,
            macroSpecs: fieldMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `field derivation diagnoses a declaration that is not a struct`() {
        assertMacroExpansion(
            """
            @Fields
            enum Choice {
                case one
            }
            """,
            expandedSource: """
                enum Choice {
                    case one
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@Fields applies to a struct declaration only.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: fieldMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }
    @Test
    func `field derivation gives members inside #if a separate position space`() {
        assertMacroExpansion(
            """
            @Fields
            struct Mixed {
                var first: Int
                #if os(macOS)
                var mac: Int
                var also: Int
                #else
                var other: Int
                #endif
                var last: Int
            }
            """,
            expandedSource: """
                struct Mixed {
                    var first: Int
                    #if os(macOS)
                    var mac: Int
                    var also: Int
                    #else
                    var other: Int
                    #endif
                    var last: Int

                    struct Fields {
                        let first = Optic.Field(identity: .init(positions: [0]), get: { (whole: Mixed) in
                                whole.first
                            }, modify: { (whole: inout Mixed, transform) in
                                transform(&whole.first)
                            })
                        #if os(macOS)
                        let mac = Optic.Field(identity: .init(positions: [-1, 0]), get: { (whole: Mixed) in
                                whole.mac
                            }, modify: { (whole: inout Mixed, transform) in
                                transform(&whole.mac)
                            })
                        let also = Optic.Field(identity: .init(positions: [-1, 1]), get: { (whole: Mixed) in
                                whole.also
                            }, modify: { (whole: inout Mixed, transform) in
                                transform(&whole.also)
                            })
                        #else
                        let other = Optic.Field(identity: .init(positions: [-2, 0]), get: { (whole: Mixed) in
                                whole.other
                            }, modify: { (whole: inout Mixed, transform) in
                                transform(&whole.other)
                            })
                        #endif
                        let last = Optic.Field(identity: .init(positions: [1]), get: { (whole: Mixed) in
                                whole.last
                            }, modify: { (whole: inout Mixed, transform) in
                                transform(&whole.last)
                            })
                    }

                    static var fields: Fields {
                        Fields()
                    }

                    #if !hasFeature(Embedded)
                    static func __fieldIdentity(of keyPath: Swift::AnyKeyPath) -> __OpticFieldIdentity? {
                        if keyPath == \\Mixed.first as Swift::AnyKeyPath {
                            return .init(positions: [0])
                        }
                        #if os(macOS)
                        if keyPath == \\Mixed.mac as Swift::AnyKeyPath {
                            return .init(positions: [-1, 0])
                        }
                        if keyPath == \\Mixed.also as Swift::AnyKeyPath {
                            return .init(positions: [-1, 1])
                        }
                        #else
                        if keyPath == \\Mixed.other as Swift::AnyKeyPath {
                            return .init(positions: [-2, 0])
                        }
                        #endif
                        if keyPath == \\Mixed.last as Swift::AnyKeyPath {
                            return .init(positions: [1])
                        }
                        return nil
                    }
                    static func __fieldName(of keyPath: Swift::AnyKeyPath) -> Swift::String? {
                        if keyPath == \\Mixed.first as Swift::AnyKeyPath {
                            return "first"
                        }
                        #if os(macOS)
                        if keyPath == \\Mixed.mac as Swift::AnyKeyPath {
                            return "mac"
                        }
                        if keyPath == \\Mixed.also as Swift::AnyKeyPath {
                            return "also"
                        }
                        #else
                        if keyPath == \\Mixed.other as Swift::AnyKeyPath {
                            return "other"
                        }
                        #endif
                        if keyPath == \\Mixed.last as Swift::AnyKeyPath {
                            return "last"
                        }
                        return nil
                    }
                    #endif
                }

                extension Mixed: __OpticFieldAccessible {
                }
                """,
            macroSpecs: fieldMacros,
            failureHandler: { failure in
                Issue.record(Comment(rawValue: failure.message))
            }
        )
    }

    @Test
    func `each branch of a nested #if has positions of its own, and the field after it goes on counting`() throws {
        let declaration: DeclSyntax = """
            struct Nested {
                #if A
                var a: Int
                #if B
                var b: Int
                #endif
                var c: Int
                #endif
                var d: Int
            }
            """
        let structure = try #require(declaration.as(StructDeclSyntax.self))
        let fields = Field.Derivation.expansion(of: structure)[0].description
        let positions = ["a": "[-1, 0]", "b": "[-2, 0]", "c": "[-1, 1]", "d": "[0]"]
        for (name, position) in positions {
            #expect(fields.contains("let \(name) = Optic.Field(identity: .init(positions: \(position))"))
        }
    }
#endif
