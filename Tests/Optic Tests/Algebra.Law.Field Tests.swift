import Optic
import Optic_Test_Support
import Testing

@Suite
struct `Algebra.Law.Field Tests` {
    struct Pair: __OpticFieldAccessible {
        struct Fields {}

        static var fields: Fields { Fields() }

        var named: Int
        var unnamed: Int

        static func __fieldIdentity(of keyPath: AnyKeyPath) -> __OpticFieldIdentity? { nil }

        static func __fieldName(of keyPath: AnyKeyPath) -> String? {
            keyPath == \Pair.named ? "named" : nil
        }
    }

    @Test
    func `a field with a name and no identity breaks the law`() {
        #expect(Algebra.Law.Field.check(\Pair.unnamed) == nil)
        #expect(Algebra.Law.Field.check(\Pair.named) != nil)
    }
}
