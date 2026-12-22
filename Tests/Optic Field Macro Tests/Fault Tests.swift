#if Macro
    public import Optic_Field_Macro
    import Testing

    @Fields
    private struct Escaped {
        var `default`: Int
    }

    @Fields
    private struct Attributed {
        @usableFromInline var usable: Int
        @available(*, deprecated) var old: Int
    }

    @Fields
    private struct Conforming: __OpticFieldAccessible {
        var value: Int
    }

    final class Reference {}

    @globalActor
    private actor Database {
        static let shared = Database()
    }

    @Database
    @Fields
    private struct Stored {
        @Database var box: Reference
    }

    public struct Hidden {
        struct Inner {}

        @Fields
        public struct Holder {
            var inner: Inner
        }
    }

    struct Surrounding {
        @Fields
        private struct Secret {
            var value: Int
        }
    }

    public enum Extensions {}

    extension Extensions {
        @Fields
        public struct Extended {
            public var value: Int
        }
    }

    private func name<Whole: __OpticFieldAccessible>(of keyPath: AnyKeyPath, in _: Whole.Type) -> String? {
        Whole.__fieldName(of: keyPath)
    }

    @Test
    func `escaped and attributed properties are fields`() {
        #expect(name(of: \Escaped.default, in: Escaped.self) == "default")
        #expect(name(of: \Attributed.usable, in: Attributed.self) == "usable")
        #expect(Mirror(reflecting: Attributed.fields).children.count == 2)
    }
#endif
