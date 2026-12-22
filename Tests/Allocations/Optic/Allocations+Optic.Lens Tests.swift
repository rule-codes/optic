#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Lens.composing(_:_:)`() {
            let lens = Self.lens
            Self.record("Optic.Lens.composing(_:_:)", expected: 1) {
                Benchmark.consume(Numbers.Lens.composing(lens, lens))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Lens.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens)`() {
            let lens = Self.lens
            Self.record("Optic.Lens.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens)", expected: 1) {
                Benchmark.consume(lens.appending(lens))
            }
        }

        // CEILING: Each converted optic and the result keep their closures in contexts of their own.
        @Test
        func `Optic.Lens.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism)`() {
            let lens = Self.lens
            let prism = Self.prism
            Self.record("Optic.Lens.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism)", expected: 3) {
                Benchmark.consume(lens.appending(prism))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Lens.identity`() {
            Self.record("Optic.Lens.identity", expected: 1) {
                Benchmark.consume(Numbers.Lens.identity)
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Lens.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Lens.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)", expected: 1) {
                Benchmark.consume(Numbers.Lens(isomorphism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Lens.init(get:set:)`() {
            Self.record("Optic.Lens.init(get:set:)", expected: 1) {
                Benchmark.consume(Numbers.Lens(get: { $0 }, set: { $1 }))
            }
        }

        @Test
        func `Optic.Lens.init(decompose:)`() {
            Self.record("Optic.Lens.init(decompose:)", expected: 0) {
                Benchmark.consume(Numbers.Lens(decompose: { (focus: $0, reconstruct: { $0 }) }))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `Optic.Lens.Sendable.appending(_:)`() {
            let lens = Numbers.Lens.Sendable(get: { $0 }, set: { $1 })
            Self.record("Optic.Lens.Sendable.appending(_:)", expected: 2) {
                Benchmark.consume(lens.appending(lens))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Lens.Sendable.identity`() {
            Self.record("Optic.Lens.Sendable.identity", expected: 2) {
                Benchmark.consume(Numbers.Lens.Sendable.identity)
            }
        }

        // CEILING: The lens keeps one closure, which captures the sendable lens's parts in one context.
        @Test
        func `Optic.Lens.init(_: Sendable)`() {
            let lens = Numbers.Lens.Sendable(get: { $0 }, set: { $1 })
            Self.record("Optic.Lens.init(_: Sendable)", expected: 1) {
                Benchmark.consume(Numbers.Lens(lens))
            }
        }
    }
#endif
