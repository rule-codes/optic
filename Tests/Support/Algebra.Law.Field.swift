#if !hasFeature(Embedded)
    public import Algebra_Test_Support
    public import Optic

    extension Algebra.Law {
        public enum Field {}
    }

    extension Algebra.Law.Field {
        public static func check<Whole: __OpticFieldAccessible, Value>(
            _ path: KeyPath<Whole, Value>
        ) -> Algebra.Law.Violation<Bool>? {
            let named = Whole.__fieldName(of: path) != nil
            let identified = Whole.__fieldIdentity(of: path) != nil
            guard named != identified else { return nil }
            return .init(law: "a field with a name has an identity", elements: [], lhs: named, rhs: identified)
        }
    }
#endif
