public import Algebra_Test_Support
public import Optic

extension Algebra.Law {
    public enum Prism {}
}

extension Algebra.Law.Prism {
    public static func extraction<Whole: __OpticPrismAccessible, Focus: Equatable>(
        _ path: KeyPath<Whole.Prisms, Optic<Whole, Whole, Focus, Focus>.Prism>,
        of focus: Focus
    ) -> Algebra.Law.Violation<Focus?>? {
        let prism = Whole.prisms[keyPath: path]
        let extracted = prism.extract(prism.embed(focus))
        guard extracted != focus else { return nil }
        return .init(law: "a prism extracts what it embedded", elements: [focus], lhs: extracted, rhs: focus)
    }

    public static func embedding<Whole: __OpticPrismAccessible & Equatable, Focus>(
        _ path: KeyPath<Whole.Prisms, Optic<Whole, Whole, Focus, Focus>.Prism>,
        of whole: Whole
    ) -> Algebra.Law.Violation<Whole>? {
        let prism = Whole.prisms[keyPath: path]
        guard let focus = prism.extract(whole) else { return nil }
        let embedded = prism.embed(focus)
        guard embedded != whole else { return nil }
        return .init(law: "a prism embeds what it extracted", elements: [whole], lhs: embedded, rhs: whole)
    }
}
