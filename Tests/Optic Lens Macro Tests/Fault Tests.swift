#if Macro
    public import Optic_Lens_Macro
    import Testing

    @Lenses
    private struct Implicit {
        var value: Int!
    }

    @Lenses
    private struct Nested<Value> {
        struct Inner {
            var value: Value?
        }
        var inner: Inner
        var value: Value
    }

    @Lenses
    private struct Aliased<Value> {
        typealias Values = [Value]
        var values: Values
        var value: Value
    }

    @Lenses
    private struct Children<Value> {
        var children: [Children]
        var value: Value
    }

    @Lenses
    private struct Named<Replacement> {
        var value: Replacement
    }

    @Lenses
    private struct Recursive {
        var kids: [Self]
    }

    @Lenses
    private struct Escaped {
        var `default`: Int
    }

    public struct Hidden {
        struct Inner {}

        @Lenses
        public struct Holder {
            var inner: Inner
        }
    }

    struct Private {
        @Lenses
        struct Holder {
            private struct Token {}
            private var token: Token = Token()
            var value: Int = 0
        }
    }

    @propertyWrapper
    struct Positional {
        var wrappedValue: Int
        init(_ value: Int) { wrappedValue = value }
    }

    @Lenses
    struct Wrapped {
        @Positional var count: Int
        var name: String

        static func sample() -> Self { .init(count: Positional(1), name: "") }
    }

    final class Reference {}

    @MainActor
    @Lenses
    private struct Isolated {
        var box: Reference
        var count: Int
    }

    @globalActor
    private actor Database {
        static let shared = Database()
    }

    @Database
    @Lenses
    private struct Stored {
        @Database var box: Reference
    }

    @Test
    func `implicitly unwrapped and generic dependent members derive lenses`() {
        #expect(Implicit.lenses.value.get(Implicit(value: 1)) == 1)
        #expect(Named<Int>.lenses.value(to: String.self).set(Named(value: 1), "one").value == "one")
        #expect(Children<Int>.lenses.value.get(Children(children: [], value: 2)) == 2)
        #expect(Recursive.lenses.kids.get(Recursive(kids: [])).isEmpty)
        #expect(Escaped.lenses.default.get(Escaped(default: 3)) == 3)
        #expect(Private.Holder.lenses.value.set(Private.Holder(), 4).value == 4)
    }

    @Test
    func `a wrapper without a wrapped value initializer keeps its lens`() {
        #expect(Wrapped.lenses.name.set(.sample(), "n").name == "n")
        #expect(Wrapped.lenses.count.set(.sample(), 9).count == 9)
    }

    @Test @MainActor
    func `an isolated struct derives isolated lenses`() {
        #expect(Isolated.lenses.count.get(Isolated(box: Reference(), count: 5)) == 5)
    }
#endif
