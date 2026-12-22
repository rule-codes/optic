#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Fold.composing(_:_:)`() {
            let fold = Self.fold
            Self.record("Optic.Fold.composing(_:_:)", expected: 1) {
                Benchmark.consume(Numbers.Fold.composing(fold, fold))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Fold.appending(_:)`() {
            let fold = Self.fold
            Self.record("Optic.Fold.appending(_:)", expected: 1) {
                Benchmark.consume(fold.appending(fold))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Fold.identity`() {
            Self.record("Optic.Fold.identity", expected: 1) {
                Benchmark.consume(Numbers.Fold.identity)
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Fold.init(_: Optic<Source, Target, Focus, Replacement>.Affine)`() {
            let affine = Self.affine
            Self.record("Optic.Fold.init(_: Optic<Source, Target, Focus, Replacement>.Affine)", expected: 1) {
                Benchmark.consume(Numbers.Fold(affine))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Fold.init(_: Optic<Source, Target, Focus, Replacement>.Lens)`() {
            let lens = Self.lens
            Self.record("Optic.Fold.init(_: Optic<Source, Target, Focus, Replacement>.Lens)", expected: 1) {
                Benchmark.consume(Numbers.Fold(lens))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Fold.init(_: Optic<Source, Target, Focus, Replacement>.Prism)`() {
            let prism = Self.prism
            Self.record("Optic.Fold.init(_: Optic<Source, Target, Focus, Replacement>.Prism)", expected: 1) {
                Benchmark.consume(Numbers.Fold(prism))
            }
        }
    }
#endif
