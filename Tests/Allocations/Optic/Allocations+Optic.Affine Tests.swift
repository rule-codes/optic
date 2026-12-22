#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Affine.composing(_:_:)`() {
            let affine = Self.affine
            Self.record("Optic.Affine.composing(_:_:)", expected: 1) {
                Benchmark.consume(Numbers.Affine.composing(affine, affine))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Affine.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine)`() {
            let affine = Self.affine
            Self.record("Optic.Affine.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine)", expected: 1) {
                Benchmark.consume(affine.appending(affine))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Affine.identity`() {
            Self.record("Optic.Affine.identity", expected: 1) {
                Benchmark.consume(Numbers.Affine.identity)
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Affine.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Affine.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)", expected: 1) {
                Benchmark.consume(Numbers.Affine(isomorphism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Affine.init(_: Optic<Source, Target, Focus, Replacement>.Lens)`() {
            let lens = Self.lens
            Self.record("Optic.Affine.init(_: Optic<Source, Target, Focus, Replacement>.Lens)", expected: 1) {
                Benchmark.consume(Numbers.Affine(lens))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Affine.init(_: Optic<Source, Target, Focus, Replacement>.Prism)`() {
            let prism = Self.prism
            Self.record("Optic.Affine.init(_: Optic<Source, Target, Focus, Replacement>.Prism)", expected: 1) {
                Benchmark.consume(Numbers.Affine(prism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Affine.init(extract:set:)`() {
            Self.record("Optic.Affine.init(extract:set:)", expected: 1) {
                Benchmark.consume(Numbers.Affine(extract: { $0 }, set: { $1 }))
            }
        }

        @Test
        func `Optic.Affine.init(decompose:)`() {
            Self.record("Optic.Affine.init(decompose:)", expected: 0) {
                Benchmark.consume(Numbers.Affine(decompose: { .right((focus: $0, reconstruct: { $0 })) }))
            }
        }
    }
#endif
