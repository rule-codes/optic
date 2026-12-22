#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        // CEILING: The sum over the overloads that share this name; each result keeps its composed closures in contexts.
        @Test
        func `>>>(_:_:)`() {
            let isomorphism = Self.isomorphism
            let lens = Self.lens
            let affine = Self.affine
            let setter = Self.setter
            let prism = Self.prism
            let traversal = Self.traversal
            let fold = Self.fold
            Self.record(">>>(_:_:)", expected: 43) {
                Benchmark.consume(isomorphism >>> lens)
                Benchmark.consume(isomorphism >>> affine)
                Benchmark.consume(isomorphism >>> setter)
                Benchmark.consume(lens >>> lens)
                Benchmark.consume(lens >>> isomorphism)
                Benchmark.consume(lens >>> prism)
                Benchmark.consume(lens >>> setter)
                Benchmark.consume(prism >>> lens)
                Benchmark.consume(prism >>> setter)
                Benchmark.consume(affine >>> affine)
                Benchmark.consume(affine >>> isomorphism)
                Benchmark.consume(affine >>> lens)
                Benchmark.consume(affine >>> prism)
                Benchmark.consume(affine >>> setter)
                Benchmark.consume(traversal >>> traversal)
                Benchmark.consume(traversal >>> setter)
                Benchmark.consume(setter >>> setter)
                Benchmark.consume(setter >>> isomorphism)
                Benchmark.consume(setter >>> lens)
                Benchmark.consume(setter >>> prism)
                Benchmark.consume(setter >>> affine)
                Benchmark.consume(setter >>> traversal)
                Benchmark.consume(fold >>> fold)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func
            `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`()
        {
            let failing = Self.failing
            Self.record(
                ">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(failing >>> failing)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let failing = Self.failing
            let backward = Self.backward
            Self.record(
                ">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(failing >>> backward)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let failing = Self.failing
            let forward = Self.forward
            Self.record(
                ">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(failing >>> forward)
            }
        }

        // CEILING: The sum over the overloads that share this name; each result keeps its composed closures in contexts.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let failing = Self.failing
            let total = Self.total
            let isomorphism = Self.isomorphism
            Self.record(">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 10) {
                Benchmark.consume(failing >>> total)
                Benchmark.consume(isomorphism >>> failing)
                Benchmark.consume(failing >>> isomorphism)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let backward = Self.backward
            let failing = Self.failing
            Self.record(
                ">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(backward >>> failing)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let backward = Self.backward
            Self.record(">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(backward >>> backward)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let backward = Self.backward
            let forward = Self.forward
            Self.record(">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(backward >>> forward)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let backward = Self.backward
            let total = Self.total
            Self.record(">>>(_:_:) where BackwardFailure: Error, Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(backward >>> total)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let forward = Self.forward
            let failing = Self.failing
            Self.record(
                ">>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable",
                expected: 2
            ) {
                Benchmark.consume(forward >>> failing)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let forward = Self.forward
            let backward = Self.backward
            Self.record(">>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(forward >>> backward)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let forward = Self.forward
            Self.record(">>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(forward >>> forward)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let forward = Self.forward
            let total = Self.total
            Self.record(">>>(_:_:) where Focus: Escapable, ForwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(forward >>> total)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let total = Self.total
            let failing = Self.failing
            Self.record(">>>(_:_:) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(total >>> failing)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let total = Self.total
            let backward = Self.backward
            Self.record(">>>(_:_:) where Focus: Escapable, NextBackwardFailure: Error, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(total >>> backward)
            }
        }

        // CEILING: The result keeps two closures, each with its parts in a context of its own.
        @Test
        func `>>>(_:_:) where Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable`() {
            let total = Self.total
            let forward = Self.forward
            Self.record(">>>(_:_:) where Focus: Escapable, NextFocus: Escapable, NextForwardFailure: Error, Replacement: Escapable, Target: Escapable", expected: 2) {
                Benchmark.consume(total >>> forward)
            }
        }

        // CEILING: The sum over the overloads that share this name; each result keeps its composed closures in contexts.
        @Test
        func `>>>(_:_:) where Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable`() {
            let total = Self.total
            let isomorphism = Self.isomorphism
            let prism = Self.prism
            Self.record(">>>(_:_:) where Focus: Escapable, NextFocus: Escapable, Replacement: Escapable, Target: Escapable", expected: 12) {
                Benchmark.consume(total >>> total)
                Benchmark.consume(isomorphism >>> isomorphism)
                Benchmark.consume(isomorphism >>> prism)
                Benchmark.consume(prism >>> prism)
                Benchmark.consume(prism >>> isomorphism)
            }
        }
    }
#endif
