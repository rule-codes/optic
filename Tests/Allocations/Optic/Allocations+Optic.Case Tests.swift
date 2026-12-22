#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The fold made from the prism captures it in one context.
        @Test
        func `Optic.Case.init(_:)`() {
            let prism = Self.prism
            Self.record("Optic.Case.init(_:)", expected: 1) {
                Benchmark.consume(Numbers.Case(prism))
            }
        }
    }
#endif
