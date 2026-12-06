import Either
import Optic
import Testing

private enum AffineChoice<Value>: Equatable where Value: Equatable {
    case value(Value)
    case empty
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
}
