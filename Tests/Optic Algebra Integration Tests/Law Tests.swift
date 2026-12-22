#if Bifunctor
    import Algebra_Test_Support
    import Either
    import Optic_Isomorphism_Macro
    import Optic_Lens_Macro
    import Optic_Algebra_Integration
    import Pair
    import Optic_Prism_Macro
    import Testing

    #if Macro
        @Lenses @Isomorphism private struct Count: Equatable { let value: Int }
        @Prisms private enum Choice: Equatable {
            case none
            case value(Int)
        }

        @Test func `lens and isomorphism laws transport the chosen algebra`() {
            let values = [-2, 0, 3].map { Count(value: $0) }
            let lens = Count.lenses.value
            for value in values {
                #expect(lens.set(value, lens.get(value)) == value)
                for replacement in [-1, 2] {
                    #expect(lens.get(lens.set(value, replacement)) == replacement)
                    #expect(lens.set(lens.set(value, replacement), 7) == lens.set(value, 7))
                }
            }
            let iso = Count.isomorphisms.memberwise
            #expect(Algebra.Law.Equation.check("record round trip", over: values, lhs: { iso.backward(iso.forward($0)) }, rhs: { $0 }) == nil)
            #expect(Algebra.Law.Equation.check("product round trip", over: [-2, 0, 3], lhs: { iso.forward(iso.backward($0)) }, rhs: { $0 }) == nil)
            let monoid = iso.transporting(Algebra.Monoid<Int>(identity: 0, combining: +))
            #expect(monoid.combining(Count(value: 2), Count(value: 3)).value == 5)
        }
    #endif
    @Test func `named isomorphisms reuse existing products and sums`() {
        #if Bifunctor
            let distribute:
                Optic<Pair<Int, Either<String, Bool>>, Pair<Int, Either<String, Bool>>, Either<Pair<Int, String>, Pair<Int, Bool>>, Either<Pair<Int, String>, Pair<Int, Bool>>>.Isomorphism =
                    .distributivity()
            for source in [Pair(2, Either<String, Bool>.left("x")), Pair(3, .right(true))] {
                let rebuilt = distribute.backward(distribute.forward(source))
                #expect(rebuilt.first == source.first)
                #expect(rebuilt.second == source.second)
            }
        #endif
        let associating: Optic<Pair<Pair<Int, String>, Bool>, Pair<Pair<Int, String>, Bool>, Pair<Int, Pair<String, Bool>>, Pair<Int, Pair<String, Bool>>>.Isomorphism =
            .associativity()
        let source = Pair(Pair(1, "x"), true)
        let rebuilt = associating.backward(associating.forward(source))
        #expect(rebuilt.first.first == 1 && rebuilt.first.second == "x" && rebuilt.second)
        let unit: Optic<Pair<Void, Int>, Pair<Void, Int>, Int, Int>.Isomorphism = .unit(leading: Void.self)
        #expect(unit.forward(unit.backward(42)) == 42)
        let trailing: Optic<Pair<Int, Void>, Pair<Int, Void>, Int, Int>.Isomorphism = .unit(trailing: Void.self)
        #expect(trailing.forward(trailing.backward(42)) == 42)
    }
    #if Macro
        @Test func `prism and affine rebuild preserve cases`() {
            let prism = Choice.prisms.value
            for value in [Choice.none, .value(1), .value(2)] {
                switch prism.match(value) {
                case .left(let remainder): #expect(remainder == value)
                case .right(let focus): #expect(prism.embed(focus) == value)
                }
            }
            for n in [-1, 0, 3] {
                switch prism.match(prism.embed(n)) {
                case .right(let value): #expect(value == n)
                case .left: Issue.record("Prism injection must match")
                }
            }
        }
    #endif

    @Test func `sum units and associativity round trip both directions`() {
        let zero: Optic<Either<Never, Int>, Either<Never, Int>, Int, Int>.Isomorphism = .zero(leading: Never.self)
        #expect(zero.forward(zero.backward(42)) == 42)
        let trailing: Optic<Either<Int, Never>, Either<Int, Never>, Int, Int>.Isomorphism = .zero(trailing: Never.self)
        #expect(trailing.forward(trailing.backward(42)) == 42)
        let iso: Optic<Either<Either<Int, String>, Bool>, Either<Either<Int, String>, Bool>, Either<Int, Either<String, Bool>>, Either<Int, Either<String, Bool>>>.Isomorphism =
            .associativity()
        let sources: [Either<Either<Int, String>, Bool>] = [.left(.left(1)), .left(.right("x")), .right(true)]
        for value in sources { #expect(iso.backward(iso.forward(value)) == value) }
        let targets: [Either<Int, Either<String, Bool>>] = [.left(1), .right(.left("x")), .right(.right(true))]
        for value in targets { #expect(iso.forward(iso.backward(value)) == value) }
    }
    @Test func `transporting gives a lawful monoid only through a lawful isomorphism`() {
        let addition = Algebra.Monoid<Int>(identity: 0, combining: +)
        let samples = [-3, 0, 4]
        let lawful = Optic<Int, Int, Int, Int>.Isomorphism(forward: { -$0 }, backward: { -$0 }).transporting(addition)
        let unlawful = Optic<Int, Int, Int, Int>.Isomorphism(forward: { $0 }, backward: { max($0, 0) }).transporting(addition)
        let triples = samples.flatMap { a in samples.flatMap { b in samples.map { c in (a, b, c) } } }

        #expect(Algebra.Law.Equation.check("left identity", over: samples, lhs: { lawful.combining(lawful.identity, $0) }, rhs: { $0 }) == nil)
        #expect(Algebra.Law.Equation.check("right identity", over: samples, lhs: { lawful.combining($0, lawful.identity) }, rhs: { $0 }) == nil)
        #expect(
            Algebra.Law.Equation.check(
                "associativity",
                over: triples,
                lhs: { lawful.combining(lawful.combining($0.0, $0.1), $0.2) },
                rhs: { lawful.combining($0.0, lawful.combining($0.1, $0.2)) }
            ) == nil
        )
        #expect(Algebra.Law.Equation.check("right identity", over: samples, lhs: { unlawful.combining($0, unlawful.identity) }, rhs: { $0 }) != nil)
    }
    @Test func `traversal identity composition and reconstruction arity`() {
        let traversal = Optic<[Int], [Int], Int, Int>.Traversal.each
        let samples = [[], [1], [1, 2, 3]]
        for source in samples {
            #expect(traversal.map(source, { $0 }).elementsEqual(source))
            #expect(traversal.map(traversal.map(source, { $0 + 1 }), { $0 * 2 }).elementsEqual(traversal.map(source, { ($0 + 1) * 2 })))
            let bazaar = traversal.decompose(source)
            #expect(bazaar.focuses.count == source.count)
            #expect(bazaar.reconstruct(source).elementsEqual(source))
        }
    }
    @Test func `the unit and zero isomorphisms of two empty sides have one name each`() {
        let leading: Optic<Pair<Void, Void>, Pair<Void, Void>, Void, Void>.Isomorphism = .unit(leading: Void.self)
        let trailing: Optic<Pair<Void, Void>, Pair<Void, Void>, Void, Void>.Isomorphism = .unit(trailing: Void.self)
        _ = (leading, trailing)
        _ = Optic<Either<Never, Never>, Either<Never, Never>, Never, Never>.Isomorphism.zero(leading: Never.self)
        _ = Optic<Either<Never, Never>, Either<Never, Never>, Never, Never>.Isomorphism.zero(trailing: Never.self)
    }
#endif
