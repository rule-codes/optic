#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.composing(_:_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.composing(_:_:)", expected: 1) {
                Benchmark.consume(Numbers.Traversal.composing(traversal, traversal))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Traversal)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Traversal)", expected: 1) {
                Benchmark.consume(traversal.appending(traversal))
            }
        }

        // CEILING: Each converted optic and the result keep their closures in contexts of their own.
        @Test
        func `Optic.Traversal.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Setter)`() {
            let traversal = Self.traversal
            let setter = Self.setter
            Self.record("Optic.Traversal.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Setter)", expected: 2) {
                Benchmark.consume(traversal.appending(setter))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Traversal.identity`() {
            Self.record("Optic.Traversal.identity", expected: 1) {
                Benchmark.consume(Numbers.Traversal.identity)
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Affine)`() {
            let affine = Self.affine
            Self.record("Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Affine)", expected: 1) {
                Benchmark.consume(Numbers.Traversal(affine))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Isomorphism)", expected: 1) {
                Benchmark.consume(Numbers.Traversal(isomorphism))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Lens)`() {
            let lens = Self.lens
            Self.record("Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Lens)", expected: 1) {
                Benchmark.consume(Numbers.Traversal(lens))
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Prism)`() {
            let prism = Self.prism
            Self.record("Optic.Traversal.init(_: Optic<Source, Target, Focus, Replacement>.Prism)", expected: 1) {
                Benchmark.consume(Numbers.Traversal(prism))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Traversal.each`() {
            Self.record("Optic.Traversal.each", expected: 1) {
                Benchmark.consume(Optic<[Int], [Int], Int, Int>.Traversal.each)
            }
        }

        // CEILING: The result keeps one closure, which captures its parts in one context.
        @Test
        func `Optic.Traversal.init(get:modify:)`() {
            Self.record("Optic.Traversal.init(get:modify:)", expected: 1) {
                Benchmark.consume(Numbers.Traversal(get: { [$0] }, modify: { $1($0) }))
            }
        }

        @Test
        func `Optic.Traversal.init(decompose:)`() {
            Self.record("Optic.Traversal.init(decompose:)", expected: 0) {
                Benchmark.consume(Numbers.Traversal(decompose: { .init(focuses: [$0], reconstruct: { $0[0] }) }))
            }
        }

        // CEILING: The focuses, their array of replacements and the closures of the decomposition each take an allocation.
        @Test
        func `Optic.Traversal.Bazaar.map(_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.Bazaar.map(_:)", expected: 4) {
                Benchmark.consume(traversal.decompose(1).map { $0 })
            }
        }

        // CEILING: The decomposition makes the array of focuses and the closure that rebuilds the target.
        @Test
        func `Optic.Traversal.get(_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.get(_:)", expected: 2) {
                Benchmark.consume(traversal.get(1))
            }
        }

        // CEILING: The decomposition makes the array of focuses and the closure that rebuilds the target.
        @Test
        func `Optic.Traversal.isEmpty(_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.isEmpty(_:)", expected: 2) {
                Benchmark.consume(traversal.isEmpty(1))
            }
        }

        // CEILING: The focuses, their array of replacements and the closures of the decomposition each take an allocation.
        @Test
        func `Optic.Traversal.map(_:_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.map(_:_:)", expected: 4) {
                Benchmark.consume(traversal.map(1) { $0 })
            }
        }

        // CEILING: The focuses, their array of replacements and the closures of the decomposition each take an allocation.
        @Test
        func `Optic.Traversal.modify(_:_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.modify(_:_:)", expected: 4) {
                Benchmark.consume(traversal.modify(1) { $0 })
            }
        }

        // CEILING: The focuses, their array of replacements and the closures of the decomposition each take an allocation.
        @Test
        func `Optic.Traversal.set(_:_:)`() {
            let traversal = Self.traversal
            Self.record("Optic.Traversal.set(_:_:)", expected: 4) {
                Benchmark.consume(traversal.set(1, 2))
            }
        }
    }
#endif
