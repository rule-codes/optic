import Either
import Optic
import Testing

func expectIsomorphismLaws<Whole: Equatable, Part: Equatable>(
    _ isomorphism: Optic<Whole, Whole, Part, Part>.Isomorphism,
    whole: Whole,
    part: Part
) {
    #expect(
        isomorphism.backward(isomorphism.forward(whole)) == whole
    )
    #expect(
        isomorphism.forward(isomorphism.backward(part)) == part
    )
}

func expectPrismLaws<Whole: Equatable, Part: Equatable>(
    _ prism: Optic<Whole, Whole, Part, Part>.Prism,
    whole: Whole,
    part: Part
) {
    guard case .right(let matched) = prism.match(prism.embed(part)) else {
        Issue.record("Expected an embedded focus to match")
        return
    }
    #expect(matched == part)

    switch prism.match(whole) {
    case .left(let unmatched):
        #expect(unmatched == whole)

    case .right(let matched):
        #expect(prism.embed(matched) == whole)
    }
}
