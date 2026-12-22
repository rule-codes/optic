#if Macro
    public import Optic_Prism_Macro
    import Testing

    @Prisms
    private indirect enum Tree<Value> {
        case leaf(Value)
        case node(Tree)
    }

    @Prisms
    private enum Named<Replacement> {
        case value(Replacement)
        case none
    }

    @Prisms
    private enum Escaped {
        case pair(`default`: Int, other: Int)
        case one(`default`: Int)
    }

    @Prisms
    private enum Partly {
        case a
        @available(*, unavailable) case b(Int)
    }

    struct Outer {
        @Prisms
        private enum Secret {
            case a
        }
    }

    public enum Extensions {}

    extension Extensions {
        @Prisms
        public enum Extended {
            case a
        }
    }

    @Test
    func `recursive, renamed and escaped enums derive prisms`() {
        #expect(Tree<Int>.prisms.leaf.extract(.leaf(1)) == 1)
        let changed: Optic<Named<Int>, Named<String>, Int, String>.Prism = Named<Int>.prisms.value(to: String.self)
        #expect(changed.extract(.value(2)) == 2)
        #expect(Escaped.prisms.one.extract(.one(default: 3)) == 3)
        #expect(Partly.prisms.a.matches(.a))
    }
#endif
