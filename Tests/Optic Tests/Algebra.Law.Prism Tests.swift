import Optic
import Optic_Test_Support
import Testing

@Suite
struct `Algebra.Law.Prism Tests` {
    enum Choice: Equatable, __OpticPrismAccessible {
        case value(Int)
        case empty

        struct Prisms {
            var value: Optic<Choice, Choice, Int, Int>.Prism {
                .init(
                    embed: { .value($0) },
                    extract: {
                        guard case .value(let value) = $0 else { return nil }
                        return value
                    }
                )
            }

            var doubled: Optic<Choice, Choice, Int, Int>.Prism {
                .init(
                    embed: { .value($0 * 2) },
                    extract: {
                        guard case .value(let value) = $0 else { return nil }
                        return value
                    }
                )
            }
        }

        static var prisms: Prisms { Prisms() }
    }

    @Test
    func `a prism of a case extracts and embeds the same value`() {
        #expect(Algebra.Law.Prism.extraction(\Choice.Prisms.value, of: 3) == nil)
        #expect(Algebra.Law.Prism.embedding(\Choice.Prisms.value, of: Choice.value(3)) == nil)
        #expect(Algebra.Law.Prism.embedding(\Choice.Prisms.value, of: Choice.empty) == nil)
    }

    @Test
    func `a prism that changes the value breaks both laws`() {
        #expect(Algebra.Law.Prism.extraction(\Choice.Prisms.doubled, of: 3) != nil)
        #expect(Algebra.Law.Prism.embedding(\Choice.Prisms.doubled, of: Choice.value(3)) != nil)
    }
}
