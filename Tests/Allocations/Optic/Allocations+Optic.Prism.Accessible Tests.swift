#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Optic
    import Testing

    extension Allocations {
        enum Suit: Int { case club, heart }

        // CEILING: Each closure keeps a context, and the closure over the empty focus is wrapped once more.
        @Test
        func `__OpticOptionalPrisms.none`() {
            Self.record("__OpticOptionalPrisms.none", expected: 3) {
                Benchmark.consume(Int?.prisms.none)
            }
        }

        // CEILING: Each closure keeps a context, and the embedding, which is a function and not a closure, is wrapped once more.
        @Test
        func `__OpticOptionalPrisms.some`() {
            Self.record("__OpticOptionalPrisms.some", expected: 3) {
                Benchmark.consume(Int?.prisms.some)
            }
        }

        // CEILING: Each closure keeps a context, and the embedding, which is a function and not a closure, is wrapped once more.
        @Test
        func `__OpticResultPrisms.success`() {
            Self.record("__OpticResultPrisms.success", expected: 3) {
                Benchmark.consume(Result<Int, CancellationError>.prisms.success)
            }
        }

        // CEILING: Each closure keeps a context, and the embedding, which is a function and not a closure, is wrapped once more.
        @Test
        func `__OpticResultPrisms.failure`() {
            Self.record("__OpticResultPrisms.failure", expected: 3) {
                Benchmark.consume(Result<Int, CancellationError>.prisms.failure)
            }
        }

        // CEILING: Each closure keeps a context, and the embedding, which is a function and not a closure, is wrapped once more.
        @Test
        func `__OpticRawValuePrisms.rawValue`() {
            Self.record("__OpticRawValuePrisms.rawValue", expected: 3) {
                Benchmark.consume(Suit.prisms.rawValue)
            }
        }

        @Test
        func `Swift::RawRepresentable.prisms`() {
            Self.record("Swift::RawRepresentable.prisms", expected: 0) {
                Benchmark.consume(Suit.prisms)
            }
        }

        @Test
        func `__OpticStringIsomorphisms.substring`() {
            Self.record("__OpticStringIsomorphisms.substring", expected: 0) {
                Benchmark.consume(String.isomorphisms.substring)
            }
        }

        // CEILING: The prism that the key path names is made at each read, with a context for each closure and one for its wrapped embedding.
        @Test
        func `__OpticPrismAccessible.is(_:)`() {
            let value: Int? = 1
            Self.record("__OpticPrismAccessible.is(_:)", expected: 99) {
                Benchmark.consume(value.is(\.some))
            }
        }

        // CEILING: The prism that the key path names is made at each read, with a context for each closure and one for its wrapped embedding.
        @Test
        func `__OpticPrismAccessible.modify(_:_:)`() {
            let value: Int? = 1
            Self.record("__OpticPrismAccessible.modify(_:_:)", expected: 3) {
                var changed = value
                changed.modify(\.some) { $0 += 1 }
                Benchmark.consume(changed)
            }
        }

        // CEILING: The prism that the key path names is made at each read, with a context for each closure and one for its wrapped embedding.
        @Test
        func `__OpticPrismAccessible.subscript(dynamicMember:)`() {
            let value: Int? = 1
            Self.record("__OpticPrismAccessible.subscript(dynamicMember:)", expected: 3) {
                Benchmark.consume(value[dynamicMember: \.some])
            }
        }
    }
#endif
