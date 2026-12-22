#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `Optic.Isomorphism.composing(_:_:)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Isomorphism.composing(_:_:)", expected: 2) {
                Benchmark.consume(Numbers.Isomorphism.composing(isomorphism, isomorphism))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `Optic.Isomorphism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism)`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Isomorphism.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism)", expected: 2) {
                Benchmark.consume(isomorphism.appending(isomorphism))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.identity`() {
            Self.record("Optic.Isomorphism.identity", expected: 2) {
                Benchmark.consume(Numbers.Isomorphism.identity)
            }
        }

        // CEILING: A closure stored with its failure as a type parameter is wrapped once, in a context of its own.
        @Test
        func `Optic.Isomorphism.adapter`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Isomorphism.adapter", expected: 2) {
                Benchmark.consume(isomorphism.adapter)
            }
        }

        // CEILING: A closure stored with its failure as a type parameter is wrapped once, in a context of its own.
        @Test
        func `Optic.Isomorphism.partial`() {
            let isomorphism = Self.isomorphism
            Self.record("Optic.Isomorphism.partial", expected: 2) {
                Benchmark.consume(isomorphism.partial)
            }
        }

        // CEILING: The isomorphism first becomes an adapter with two closures, and the result keeps two more, each in a context.
        @Test
        func `Optic.Isomorphism.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<ForwardFailure, BackwardFailure>)`() {
            let isomorphism = Self.isomorphism
            let partial = Self.partial
            Self.record("Optic.Isomorphism.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<ForwardFailure, BackwardFailure>)", expected: 4) {
                Benchmark.consume(isomorphism.appending(partial))
            }
        }
    }
#endif
