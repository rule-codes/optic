#if os(macOS)
    import Compiler_Test_Support
    import Foundation
    import Standard_Library_Extensions_Test_Support
    import Testing

    extension `Optic Tests`.Integration {
        @Test
        fileprivate func `Adapter failure axes and ownership compile exactly`() throws {
            let fixtures = try #require(Bundle.module.resourceURL).appendingPathComponent("Fixtures")
            let products = try Compiler.Products(holding: "Optic", above: Bundle.module)
            let run = try Compiler.run(
                [
                    "-typecheck",
                    "-swift-version", "6",
                    "-strict-memory-safety",
                    "-enable-upcoming-feature", "ExistentialAny",
                    "-enable-upcoming-feature", "InternalImportsByDefault",
                    "-enable-upcoming-feature", "MemberImportVisibility",
                    "-warnings-as-errors",
                    "-enable-upcoming-feature", "NonisolatedNonsendingByDefault",
                    "-enable-experimental-feature", "Lifetimes",
                    "-enable-experimental-feature", "MoveOnlyTuples",
                    "-module-name", "Proof",
                ] + products.search + [fixtures.appendingPathComponent("Adapter Capabilities.swift").path]
            )

            #expect(run.succeeded, "Fixture did not typecheck:\n\(run.output)")
        }

        @Test(.hang)
        fileprivate func `relaxing either result position loses nonescapable inputs`() throws {
            let fixtures = try #require(Bundle.module.resourceURL).appendingPathComponent("Fixtures")
            let products = try Compiler.Products(holding: "Either", above: Bundle.module)
            let scratch = FileManager.default.temporaryDirectory
                .appendingPathComponent("swift-optic-\(UUID().uuidString)")
            try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: scratch) }
            let arguments =
                [
                    "-swift-version", "6",
                    "-strict-memory-safety",
                    "-enable-experimental-feature", "Lifetimes",
                    "-enable-experimental-feature", "MoveOnlyTuples",
                ] + products.search

            let library = try Compiler.run(
                [
                    "-emit-module",
                    "-parse-as-library",
                    "-module-name", "ArrowFixture",
                    "-emit-module-path", scratch.appendingPathComponent("ArrowFixture.swiftmodule").path,
                ] + arguments + [fixtures.appendingPathComponent("Nonescapable Escaping Result Library.swift").path]
            )
            try #require(library.succeeded, "Fixture library did not compile:\n\(library.output)")

            let run = try Compiler.run(
                ["-typecheck", "-module-name", "Proof", "-I", scratch.path]
                    + arguments + [fixtures.appendingPathComponent("Nonescapable Escaping Result.swift").path]
            )

            #expect(run.rejected, "Fixture unexpectedly typechecked")
            #expect(run.resolved, "\(run.output)")
            #expect(run.output.contains("type 'Probe.Target' does not conform to protocol 'Escapable'"))
            #expect(run.output.contains("type 'Probe.Focus' does not conform to protocol 'Escapable'"))
        }
    }
#endif
