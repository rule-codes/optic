#if Bifunctor
    public import Algebra
    import Bifunctor
    public import Either
    public import Optic
    public import Pair

    extension Optic.Isomorphism
    where
        Source: Copyable & Escapable,
        Target: Copyable & Escapable,
        Focus: Copyable & Escapable,
        Replacement: Copyable & Escapable,
        Source == Target,
        Focus == Replacement
    {
        public func transporting(_ monoid: Algebra::Algebra.Monoid<Focus>) -> Algebra::Algebra.Monoid<Source> {
            monoid.transported(to: { self.backward($0) }, from: { self.forward($0) })
        }
    }

    extension Optic.Isomorphism where Source == Target, Focus == Replacement {
        /// The product associativity isomorphism `(A × B) × C ≅ A × (B × C)`.
        public static func associativity<A, B, C>() -> Self
        where Source == Pair<Pair<A, B>, C>, Focus == Pair<A, Pair<B, C>> {
            .init(
                forward: { Pair($0.first.first, Pair($0.first.second, $0.second)) },
                backward: { Pair(Pair($0.first, $0.second.first), $0.second.second) }
            )
        }

        @available(*, deprecated, renamed: "associativity()")
        public static func productAssociativity<A, B, C>() -> Self
        where Source == Pair<Pair<A, B>, C>, Focus == Pair<A, Pair<B, C>> {
            associativity()
        }

        /// The sum associativity isomorphism `(A + B) + C ≅ A + (B + C)`.
        public static func associativity<A, B, C>() -> Self
        where Source == Either<Either<A, B>, C>, Focus == Either<A, Either<B, C>> {
            .init(
                forward: { value in
                    switch value {
                    case .left(.left(let a)): return .left(a)
                    case .left(.right(let b)): return .right(.left(b))
                    case .right(let c): return .right(.right(c))
                    }
                },
                backward: { value in
                    switch value {
                    case .left(let a): return .left(.left(a))
                    case .right(.left(let b)): return .left(.right(b))
                    case .right(.right(let c)): return .right(c)
                    }
                }
            )
        }

        @available(*, deprecated, renamed: "associativity()")
        public static func sumAssociativity<A, B, C>() -> Self
        where Source == Either<Either<A, B>, C>, Focus == Either<A, Either<B, C>> {
            associativity()
        }

        /// The left unit isomorphism `1 × A ≅ A`.
        public static func unit() -> Self where Source == Pair<Void, Focus> {
            .init(forward: { $0.second }, backward: { Pair((), $0) })
        }

        @available(*, deprecated, renamed: "unit()")
        public static func leftUnit() -> Self where Source == Pair<Void, Focus> {
            unit()
        }

        /// The right unit isomorphism `A × 1 ≅ A`.
        public static func unit() -> Self where Source == Pair<Focus, Void> {
            .init(forward: { $0.first }, backward: { Pair($0, ()) })
        }

        @available(*, deprecated, renamed: "unit()")
        public static func rightUnit() -> Self where Source == Pair<Focus, Void> {
            unit()
        }

        /// The left zero isomorphism `0 + A ≅ A`.
        public static func zero() -> Self where Source == Either<Never, Focus> {
            .init(forward: { $0.value }, backward: { .right($0) })
        }

        @available(*, deprecated, renamed: "zero()")
        public static func leftZero() -> Self where Source == Either<Never, Focus> {
            zero()
        }

        /// The right zero isomorphism `A + 0 ≅ A`.
        public static func zero() -> Self where Source == Either<Focus, Never> {
            .init(forward: { $0.value }, backward: { .left($0) })
        }

        @available(*, deprecated, renamed: "zero()")
        public static func rightZero() -> Self where Source == Either<Focus, Never> {
            zero()
        }

        /// The distributivity isomorphism `A × (B + C) ≅ (A × B) + (A × C)`.
        public static func distributivity<A, B, C>() -> Self
        where Source == Pair<A, Either<B, C>>, Focus == Either<Pair<A, B>, Pair<A, C>> {
            .init(
                forward: { Bifunctor.Distributivity.distribute($0) },
                backward: { Bifunctor.Distributivity.factor($0) }
            )
        }
    }

    @available(*, deprecated, renamed: "Optic.Isomorphism")
    public typealias AlgebraicIsomorphisms<Source, Target, Focus, Replacement> =
        Optic<Source, Target, Focus, Replacement>.Isomorphism
#endif
