#if Macro
    public import Optic_Isomorphism_Macro
    import Testing

    @Isomorphism
    private struct Empty {}

    @Isomorphism
    private struct Nested<Value> {
        struct Inner {
            var value: Value?
        }
        var inner: Inner
        var value: Value
    }

    @Isomorphism
    private struct Named<Replacement> {
        var value: Replacement
    }

    @Isomorphism
    private struct Recursive {
        var kids: [Self]
    }

    @Isomorphism
    private struct Escaped {
        var `default`: Int
        var other: Int
    }

    public struct Hidden {
        struct Inner {}

        @Isomorphism
        public struct Holder {
            var inner: Inner
        }
    }

    final class Reference {}

    @MainActor
    @Isomorphism
    private struct Isolated {
        var box: Reference
    }

    @Test
    func `empty, recursive and escaped structs derive isomorphisms`() {
        _ = Empty.isomorphisms.memberwise.backward(Empty.isomorphisms.memberwise.forward(Empty()))
        #expect(Named<Int>.isomorphisms.memberwise(to: String.self).backward("a").value == "a")
        #expect(Recursive.isomorphisms.memberwise.forward(Recursive(kids: [])).isEmpty)
        #expect(Escaped.isomorphisms.memberwise.backward((1, 2)).default == 1)
    }
#endif
