#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.composing(_:_:)`() {
            let setter = Self.setter
            Self.record("Optic.Setter.composing(_:_:)", expected: 1) {
                Benchmark.consume(Numbers.Setter.composing(setter, setter))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.appending(_:)`() {
            let setter = Self.setter
            Self.record("Optic.Setter.appending(_:)", expected: 1) {
                Benchmark.consume(setter.appending(setter))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Setter.identity`() {
            Self.record("Optic.Setter.identity", expected: 1) {
                Benchmark.consume(Numbers.Setter.identity)
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Affine)`() {
            let affine = Self.affine
            Self.record("Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Affine)", expected: 1) {
                Benchmark.consume(Numbers.Setter(affine))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)", expected: 1) {
                Benchmark.consume(Numbers.Setter(isomorphism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Lens)`() {
            let lens = Self.lens
            Self.record("Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Lens)", expected: 1) {
                Benchmark.consume(Numbers.Setter(lens))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Prism)`() {
            let prism = Self.prism
            Self.record("Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Prism)", expected: 1) {
                Benchmark.consume(Numbers.Setter(prism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Traversal)`() {
            let traversal = Self.traversal
            Self.record("Optic.Setter.init(_: Optic<Source, Target, Focus, Replacement>.Traversal)", expected: 1) {
                Benchmark.consume(Numbers.Setter(traversal))
            }
        }
    }
#endif
