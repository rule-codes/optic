#if (os(macOS) || os(Linux)) && !DEBUG
    import Algebra
    import Benchmark
    import Either
    import Optic
    import Optic_Algebra_Integration
    import Pair
    import Testing

    extension Allocations {
        typealias Numbers = Optic<Int, Int, Int, Int>

        // CEILING: The transported monoid keeps its closures, with the isomorphism and the monoid they capture.
        @Test
        func `Optic.Isomorphism.transporting(_:)`() {
            let isomorphism = Numbers.Isomorphism.identity
            let monoid = Algebra.Monoid<Int>(identity: 0, combining: { $0 + $1 })
            Self.record("Optic.Isomorphism.transporting(_:)", expected: 3) {
                Benchmark.consume(isomorphism.transporting(monoid))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.associativity() where Focus == Either<A, Either<B, C>>, Focus == Replacement, Source == Either<Either<A, B>, C>, Source == Target`() {
            Self.record("Optic.Isomorphism.associativity() where Focus == Either<A, Either<B, C>>, Focus == Replacement, Source == Either<Either<A, B>, C>, Source == Target", expected: 2) {
                Benchmark.consume(Optic<Either<Either<Int, Int>, Int>, Either<Either<Int, Int>, Int>, Either<Int, Either<Int, Int>>, Either<Int, Either<Int, Int>>>.Isomorphism.associativity())
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.associativity() where Focus == Pair<A, Pair<B, C>>, Focus == Replacement, Source == Pair<Pair<A, B>, C>, Source == Target`() {
            Self.record("Optic.Isomorphism.associativity() where Focus == Pair<A, Pair<B, C>>, Focus == Replacement, Source == Pair<Pair<A, B>, C>, Source == Target", expected: 2) {
                Benchmark.consume(Optic<Pair<Pair<Int, Int>, Int>, Pair<Pair<Int, Int>, Int>, Pair<Int, Pair<Int, Int>>, Pair<Int, Pair<Int, Int>>>.Isomorphism.associativity())
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.distributivity()`() {
            Self.record("Optic.Isomorphism.distributivity()", expected: 2) {
                Benchmark.consume(
                    Optic<Pair<Int, Either<Int, Int>>, Pair<Int, Either<Int, Int>>, Either<Pair<Int, Int>, Pair<Int, Int>>, Either<Pair<Int, Int>, Pair<Int, Int>>>.Isomorphism.distributivity()
                )
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.unit(trailing:) where Focus == Replacement, Source == Pair<Focus, Void>, Source == Target`() {
            Self.record("Optic.Isomorphism.unit(trailing:) where Focus == Replacement, Source == Pair<Focus, Void>, Source == Target", expected: 2) {
                Benchmark.consume(Optic<Pair<Int, Void>, Pair<Int, Void>, Int, Int>.Isomorphism.unit(trailing: Void.self))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.unit(leading:) where Focus == Replacement, Source == Pair<Void, Focus>, Source == Target`() {
            Self.record("Optic.Isomorphism.unit(leading:) where Focus == Replacement, Source == Pair<Void, Focus>, Source == Target", expected: 2) {
                Benchmark.consume(Optic<Pair<Void, Int>, Pair<Void, Int>, Int, Int>.Isomorphism.unit(leading: Void.self))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.zero(trailing:) where Focus == Replacement, Source == Either<Focus, Never>, Source == Target`() {
            Self.record("Optic.Isomorphism.zero(trailing:) where Focus == Replacement, Source == Either<Focus, Never>, Source == Target", expected: 2) {
                Benchmark.consume(Optic<Either<Int, Never>, Either<Int, Never>, Int, Int>.Isomorphism.zero(trailing: Never.self))
            }
        }

        // CEILING: A closure in generic code keeps the type parameters in a context, one for each closure of the optic.
        @Test
        func `Optic.Isomorphism.zero(leading:) where Focus == Replacement, Source == Either<Never, Focus>, Source == Target`() {
            Self.record("Optic.Isomorphism.zero(leading:) where Focus == Replacement, Source == Either<Never, Focus>, Source == Target", expected: 2) {
                Benchmark.consume(Optic<Either<Never, Int>, Either<Never, Int>, Int, Int>.Isomorphism.zero(leading: Never.self))
            }
        }
    }
#endif
