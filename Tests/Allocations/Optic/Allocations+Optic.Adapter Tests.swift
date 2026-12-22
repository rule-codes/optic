#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let total = Self.total
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(total.appending(total))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where BackwardFailure == Never, Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let forward = Self.forward
            let total = Self.total
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where BackwardFailure == Never, Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(forward.appending(total))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let backward = Self.backward
            let total = Self.total
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(backward.appending(total))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let failing = Self.failing
            let total = Self.total
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, Never>) where Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(failing.appending(total))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let total = Self.total
            let backward = Self.backward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(total.appending(backward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let forward = Self.forward
            let backward = Self.backward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(forward.appending(backward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let backward = Self.backward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(backward.appending(backward))
            }
        }

        // CEILING: The isomorphism first becomes an adapter with two closures, and the result keeps two more, each in a context.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`()
        {
            let failing = Self.failing
            let backward = Self.backward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<Never, NextBackwardFailure>) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 3
            ) {
                Benchmark.consume(failing.appending(backward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let total = Self.total
            let forward = Self.forward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(total.appending(forward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where BackwardFailure == Never, Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let forward = Self.forward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where BackwardFailure == Never, Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(forward.appending(forward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let backward = Self.backward
            let forward = Self.forward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where Focus: Escapable, ForwardFailure == Never, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(backward.appending(forward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let failing = Self.failing
            let forward = Self.forward
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, Never>) where Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(failing.appending(forward))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let total = Self.total
            let failing = Self.failing
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(total.appending(failing))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let forward = Self.forward
            let failing = Self.failing
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where BackwardFailure == Never, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(forward.appending(failing))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let backward = Self.backward
            let failing = Self.failing
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where Focus: Escapable, ForwardFailure == Never, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(backward.appending(failing))
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let failing = Self.failing
            Self.record(
                "Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Adapter<NextForwardFailure, NextBackwardFailure>) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(failing.appending(failing))
            }
        }

        // CEILING: The isomorphism first becomes an adapter with two closures, and the result keeps two more, each in a context.
        @Test
        func `Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism)`() {
            let failing = Self.failing
            let isomorphism = Self.isomorphism
            Self.record("Optic.Adapter.appending(_: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism)", expected: 4) {
                Benchmark.consume(failing.appending(isomorphism))
            }
        }
    }
#endif
