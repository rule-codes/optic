import Either
import Optic
import Testing

private enum AffineChoice<Value>: Equatable where Value: Equatable {
    case value(Value)
    case empty
}

private func valuePrism<Value: Equatable>() -> Optic<AffineChoice<Value>, AffineChoice<Value>, Value, Value>.Prism {
    .init(
        embed: AffineChoice<Value>.value,
        extract: { source in
            if case .value(let value) = source { return value }
            return nil
        }
    )
}

extension `Affine Tests`.Unit {
    fileprivate var traversal: Optic<AffineChoice<Int>, AffineChoice<String>, Int, String>.Affine {
        .init(
            decompose: {
                switch $0 {
                case .value(let value):
                    .right((focus: value, reconstruct: AffineChoice<String>.value))

                case .empty:
                    .left(.empty)
                }
            }
        )
    }

    @Test
    fileprivate func `matching source transforms its focus and target`() {
        #expect(traversal.map(.value(1)) { "\($0 + 1)" } == .value("2"))
    }

    @Test
    fileprivate func `nonmatching source supplies its transformed target`() {
        #expect(traversal.map(.empty) { "\($0)" } == .empty)
    }

    @Test
    fileprivate func `a miss returns the source unchanged and never calls the transform`() {
        let prism: Optic<AffineChoice<Int>, AffineChoice<Int>, Int, Int>.Prism = valuePrism()
        let affine = Optic<AffineChoice<Int>, AffineChoice<Int>, Int, Int>.Affine(prism)
        var calls = 0
        var source = AffineChoice<Int>.empty

        #expect(
            prism.map(.empty) {
                calls += 1
                return $0
            } == .empty
        )
        #expect(
            prism.modify(.empty) {
                calls += 1
                return $0
            } == .empty
        )
        prism.modify(&source) { _ in calls += 1 }
        #expect(
            affine.map(.empty) {
                calls += 1
                return $0
            } == .empty
        )
        #expect(
            affine.modify(.empty) {
                calls += 1
                return $0
            } == .empty
        )
        affine.modify(&source) { _ in calls += 1 }
        #expect(affine.set(.empty, 9) == .empty)
        for setter in [Optic<AffineChoice<Int>, AffineChoice<Int>, Int, Int>.Setter(prism), .init(affine)] {
            #expect(
                setter.over(.empty) {
                    calls += 1
                    return $0
                } == .empty
            )
            #expect(setter.set(.empty, to: 9) == .empty)
        }
        #expect(source == .empty)
        #expect(calls == 0)
    }

    @Test
    fileprivate func `a composed prism or affine that misses inside rebuilds the whole`() {
        let outer: Optic<AffineChoice<AffineChoice<Int>>, AffineChoice<AffineChoice<Int>>, AffineChoice<Int>, AffineChoice<Int>>.Prism =
            valuePrism()
        let inner: Optic<AffineChoice<Int>, AffineChoice<Int>, Int, Int>.Prism = valuePrism()
        let prism = outer.appending(inner)
        let affine = Optic<AffineChoice<AffineChoice<Int>>, AffineChoice<AffineChoice<Int>>, AffineChoice<Int>, AffineChoice<Int>>
            .Affine(outer)
            .appending(Optic<AffineChoice<Int>, AffineChoice<Int>, Int, Int>.Affine(inner))

        guard case .left(let matched) = prism.match(.value(.empty)) else {
            Issue.record("Expected the inner prism to miss")
            return
        }
        #expect(matched == .value(.empty))
        guard case .left(let decomposed) = affine.decompose(.value(.empty)) else {
            Issue.record("Expected the inner affine to miss")
            return
        }
        #expect(decomposed == .value(.empty))
    }
}
