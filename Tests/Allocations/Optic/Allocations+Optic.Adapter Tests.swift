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
    }
#endif
