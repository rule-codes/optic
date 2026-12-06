#if Macro
    #if os(macOS)
        import Compiler_Test_Support
        import Foundation
        import Testing

        extension `Prism Tests`.Integration {
            @Test
            fileprivate func `public consumers preserve syntax access and ownership boundaries`() throws {
                let files = FileManager.default
                let products = try Compiler.Products(holding: "Optic Prism Macro", above: Bundle.module)
                let fixtures = try #require(Bundle.module.resourceURL)
                    .appendingPathComponent("Fixtures")
                let scratch = files.temporaryDirectory.appendingPathComponent("prism-compiler-\(UUID().uuidString)")
                try files.createDirectory(at: scratch, withIntermediateDirectories: true)
                defer { try? files.removeItem(at: scratch) }

                let arguments =
                    [
                        "-swift-version", "6",
                        "-strict-memory-safety",
                        "-enable-upcoming-feature", "ExistentialAny",
                        "-enable-upcoming-feature", "InternalImportsByDefault",
                        "-enable-upcoming-feature", "MemberImportVisibility",
                        "-warnings-as-errors",
                        "-enable-upcoming-feature", "NonisolatedNonsendingByDefault",
                        "-enable-upcoming-feature", "InferIsolatedConformances",
                        "-enable-experimental-feature", "Lifetimes",
                        "-enable-experimental-feature", "MoveOnlyTuples",
                        "-module-cache-path", scratch.appendingPathComponent("ModuleCache").path,
                        "-I", scratch.path,
                    ] + products.search + (try products.plugins(["Optic Macro Plugin"]))
                let library = try Compiler.run(
                    arguments + [
                        "-emit-module", "-parse-as-library",
                        "-module-name", "AccessibilityFixture",
                        "-emit-module-path", scratch.appendingPathComponent("AccessibilityFixture.swiftmodule").path,
                        fixtures.appendingPathComponent("Accessibility Library.swift").path,
                    ]
                )
                try #require(library.succeeded, "Public fixture failed to compile:\n\(library.output)")

                let cases: [(name: String, diagnostic: String?)] = [
                    ("Public Consumer.swift", nil),
                    ("Bare Function Member.swift", "has no member 'leaf'"),
                    ("Lookup Requires Opt In.swift", "enum case 'leaf' cannot be used as an instance member"),
                    ("Lookup Requires Copyable Source.swift", "requires that 'Linear.Node' conform to 'Copyable'"),
                    ("Lookup Requires Copyable Payload.swift", "requires that 'Token' conform to 'Copyable'"),
                ]
                for fixture in cases {
                    let result = try Compiler.run(
                        arguments + [
                            "-typecheck", "-module-name", "Consumer",
                            fixtures.appendingPathComponent(fixture.name).path,
                        ]
                    )
                    if let expected = fixture.diagnostic {
                        #expect(result.rejected, "\(fixture.name) unexpectedly compiled")
                        #expect(result.output.contains(expected), "\(fixture.name):\n\(result.output)")
                        #expect(result.resolved, "\(result.output)")
                    } else {
                        #expect(result.succeeded, "\(fixture.name):\n\(result.output)")
                    }
                }
            }
        }

        @Suite
        struct `Prism Tests` {
            @Suite struct Integration {}
        }
    #endif
#endif
