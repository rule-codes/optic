#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `Optic.Prism.composing(_:_:)`() {
            let prism = Self.prism
            Self.record("Optic.Prism.composing(_:_:)", expected: 2) {
                Benchmark.consume(Numbers.Prism.composing(prism, prism))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism)`() {
            let prism = Self.prism
            Self.record("Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism)", expected: 2) {
                Benchmark.consume(prism.appending(prism))
            }
        }

        // CEILING: Each converted optic and the result keep their closures in contexts of their own.
        @Test
        func `Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism)`() {
            let prism = Self.prism
            let isomorphism = Self.isomorphism
            Self.record("Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism)", expected: 3) {
                Benchmark.consume(prism.appending(isomorphism))
            }
        }

        // CEILING: Each converted optic and the result keep their closures in contexts of their own.
        @Test
        func `Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens)`() {
            let prism = Self.prism
            let lens = Self.lens
            Self.record("Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens)", expected: 3) {
                Benchmark.consume(prism.appending(lens))
            }
        }

        // CEILING: Each converted optic and the result keep their closures in contexts of their own.
        @Test
        func `Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Setter)`() {
            let prism = Self.prism
            let setter = Self.setter
            Self.record("Optic.Prism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Setter)", expected: 2) {
                Benchmark.consume(prism.appending(setter))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Prism.identity`() {
            Self.record("Optic.Prism.identity", expected: 2) {
                Benchmark.consume(Numbers.Prism.identity)
            }
        }

        // CEILING: The match captures the isomorphism in one context; the embedding is its backward closure.
        @Test
        func `Optic.Prism.init(_:)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Prism.init(_:)", expected: 1) {
                Benchmark.consume(Numbers.Prism(isomorphism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Prism.affine`() {
            let prism = Self.prism
            Self.record("Optic.Prism.affine", expected: 1) {
                Benchmark.consume(prism.affine)
            }
        }

        // CEILING: The match and the embedding each capture the value, and the closure over the empty focus is wrapped once more.
        @Test
        func `Optic.Prism.fixed(_:)`() {
            Self.record("Optic.Prism.fixed(_:)", expected: 3) {
                Benchmark.consume(Optic<Int, Int, Void, Void>.Prism.fixed(1))
            }
        }

        // CEILING: The match captures the extraction in one context, and the embedding is wrapped once.
        @Test
        func `Optic.Prism.init(embed:extract:)`() {
            Self.record("Optic.Prism.init(embed:extract:)", expected: 2) {
                Benchmark.consume(Numbers.Prism(embed: { $0 }, extract: { $0 }))
            }
        }

        // CEILING: The member prism is made at the read, with three contexts, and the composed prism keeps two closures.
        @Test
        func `Optic.Prism.subscript(dynamicMember:)`() {
            let prism = Optic<Int?, Int?, Int?, Int?>.Prism.identity
            Self.record("Optic.Prism.subscript(dynamicMember:)", expected: 5) {
                Benchmark.consume(prism.some)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `Optic.Prism.Sendable.appending(_:)`() {
            let prism = Numbers.Prism.Sendable(embed: { $0 }, extract: { $0 })
            Self.record("Optic.Prism.Sendable.appending(_:)", expected: 2) {
                Benchmark.consume(prism.appending(prism))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Prism.Sendable.identity`() {
            Self.record("Optic.Prism.Sendable.identity", expected: 2) {
                Benchmark.consume(Numbers.Prism.Sendable.identity)
            }
        }
    }
#endif
