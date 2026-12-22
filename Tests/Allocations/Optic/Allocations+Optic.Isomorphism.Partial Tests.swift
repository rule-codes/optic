#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<Never, Never>) where BackwardFailure == Never, Focus == Replacement, Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, Source == Target, Source: Escapable`()
        {
            let total = Self.isomorphism.partial
            Self.record(
                "Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<Never, Never>) where BackwardFailure == Never, Focus == Replacement, Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, Source == Target, Source: Escapable",
                expected: 2
            ) {
                Benchmark.consume(total.appending(total))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<Never, Never>) where Focus == Replacement, Focus: Escapable, NextFocus: Escapable, Source == Target, Source: Escapable`()
        {
            let partial = Self.partial
            let total = Self.isomorphism.partial
            Self.record(
                "Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<Never, Never>) where Focus == Replacement, Focus: Escapable, NextFocus: Escapable, Source == Target, Source: Escapable",
                expected: 2
            ) {
                Benchmark.consume(partial.appending(total))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<NextForwardFailure, NextBackwardFailure>) where BackwardFailure == Never, Focus == Replacement, Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Source == Target, Source: Escapable`()
        {
            let total = Self.isomorphism.partial
            let partial = Self.partial
            Self.record(
                "Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<NextForwardFailure, NextBackwardFailure>) where BackwardFailure == Never, Focus == Replacement, Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Source == Target, Source: Escapable",
                expected: 2
            ) {
                Benchmark.consume(total.appending(partial))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<NextForwardFailure, NextBackwardFailure>) where Focus == Replacement, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Source == Target, Source: Escapable`()
        {
            let partial = Self.partial
            Self.record(
                "Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism.Partial<NextForwardFailure, NextBackwardFailure>) where Focus == Replacement, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Source == Target, Source: Escapable",
                expected: 2
            ) {
                Benchmark.consume(partial.appending(partial))
            }
        }

        // CEILING: The isomorphism first becomes an adapter with two closures, and the result keeps two more, each in a context.
        @Test
        func `Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism)`() {
            let partial = Self.partial
            let isomorphism = Self.isomorphism
            Self.record("Optic.Isomorphism.Partial.appending(_: Optic<Focus, Focus, NextFocus, NextFocus>.Isomorphism)", expected: 4) {
                Benchmark.consume(partial.appending(isomorphism))
            }
        }

        @Test
        func `Optic.Isomorphism.Partial.forward`() {
            let partial = Self.partial
            Self.record("Optic.Isomorphism.Partial.forward", expected: 0) {
                Benchmark.consume(partial.forward)
            }
        }

        @Test
        func `Optic.Isomorphism.Partial.backward`() {
            let partial = Self.partial
            Self.record("Optic.Isomorphism.Partial.backward", expected: 0) {
                Benchmark.consume(partial.backward)
            }
        }

        @Test
        func `Optic.Isomorphism.Partial.reversed`() {
            let partial = Self.partial
            Self.record("Optic.Isomorphism.Partial.reversed", expected: 0) {
                Benchmark.consume(partial.reversed)
            }
        }
    }
#endif
