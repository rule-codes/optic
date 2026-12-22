#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The joined positions are one array, and the two closures each keep their parts in a context.
        @Test
        func `Optic.Field.appending(_:)`() {
            let field = Self.field
            Self.record("Optic.Field.appending(_:)", expected: 3) {
                Benchmark.consume(field.appending(field))
            }
        }

        @Test
        func `Optic.Field.init(identity:get:modify:)`() {
            let identity = Self.identity
            Self.record("Optic.Field.init(identity:get:modify:)", expected: 0) {
                Benchmark.consume(Numbers.Field(identity: identity, get: { $0 }, modify: { $1(&$0) }))
            }
        }

        // CEILING: The lens keeps one closure, which captures the closure that replaces the focus.
        @Test
        func `Optic.Field.lens`() {
            let field = Self.field
            Self.record("Optic.Field.lens", expected: 2) {
                Benchmark.consume(field.lens)
            }
        }

        // CEILING: The joined positions are one array.
        @Test
        func `__OpticFieldIdentity.appending(_:)`() {
            let identity = Self.identity
            Self.record("__OpticFieldIdentity.appending(_:)", expected: 1) {
                Benchmark.consume(identity.appending(identity))
            }
        }

        @Test
        func `Optic.Field.set(_:to:)`() {
            let field = Self.field
            Self.record("Optic.Field.set(_:to:)", expected: 0) {
                var source = 1
                field.set(&source, to: 2)
                Benchmark.consume(source)
            }
        }
    }
#endif
