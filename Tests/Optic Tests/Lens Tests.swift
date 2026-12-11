import Optic
import Testing

private struct Patron: Equatable {
    var name: String
    var age: Int
}

private struct Box<Value>: Equatable where Value: Equatable {
    var value: Value
}

extension `Lens Tests`.Unit {
    fileprivate var lens: Optic<Patron, Patron, String, String>.Lens {
        .init(
            decompose: { whole in
                (
                    focus: whole.name,
                    reconstruct: { replacement in
                        var target = whole
                        target.name = replacement
                        return target
                    }
                )
            }
        )
    }

    @Test
    fileprivate func `setting the viewed part is identity`() {
        let person = Patron(name: "Blob", age: 1)
        #expect(lens.set(person, lens.get(person)) == person)
    }

    @Test
    fileprivate func `viewing after setting returns the new part`() {
        let person = Patron(name: "Blob", age: 1)
        #expect(lens.get(lens.set(person, "Blob Jr.")) == "Blob Jr.")
    }

    @Test
    fileprivate func `later setting supersedes earlier setting`() {
        let person = Patron(name: "Blob", age: 1)
        let sequential = lens.set(lens.set(person, "First"), "Second")
        #expect(sequential == lens.set(person, "Second"))
    }

    @Test
    fileprivate func `polymorphic lens changes focus and structure types`() {
        let lens = Optic<Box<Int>, Box<String>, Int, String>.Lens(
            decompose: { source in
                (
                    focus: source.value,
                    reconstruct: { Box<String>(value: $0) }
                )
            }
        )

        let source = Box(value: 42)
        #expect(lens.get(source) == 42)
        #expect(lens.set(source, "forty-two") == Box(value: "forty-two"))
    }

    @Test
    fileprivate func `an initializer accepts closures that break the optic laws`() {
        let unlawful = Optic<Patron, Patron, String, String>.Lens(
            decompose: { whole in (focus: whole.name, reconstruct: { _ in whole }) }
        )
        let person = Patron(name: "Blob", age: 1)
        #expect(unlawful.get(unlawful.set(person, "Blob Jr.")) != "Blob Jr.")
    }
}
