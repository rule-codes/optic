import Testing

@testable import Optic

@Suite
@MainActor
struct `Setter Tests` {

    struct User: Equatable, Sendable {
        var name: String
        var age: Int
    }

    static let nameSetter = Optic<User, User, String, String>.Setter(
        modify: { user, f in User(name: f(user.name), age: user.age) }
    )

    static let ageSetter = Optic<User, User, Int, Int>.Setter(
        modify: { user, f in User(name: user.name, age: f(user.age)) }
    )

    static let eachInArray = Optic<[Int], [Int], Int, Int>.Setter(
        modify: { array, f in array.map(f) }
    )

    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

@MainActor
extension `Setter Tests`.Unit {

    @Test
    func `over applies transform to focused part`() {
        let alice = `Setter Tests`.User(name: "Alice", age: 30)
        let upper = `Setter Tests`.nameSetter.over(alice) { $0.uppercased() }
        #expect(upper == `Setter Tests`.User(name: "ALICE", age: 30))
    }

    @Test
    func `set replaces focused part with constant`() {
        let alice = `Setter Tests`.User(name: "Alice", age: 30)
        let bob = `Setter Tests`.nameSetter.set(alice, to: "Bob")
        #expect(bob == `Setter Tests`.User(name: "Bob", age: 30))
    }

    @Test
    func `over with inout mutates in place`() {
        var alice = `Setter Tests`.User(name: "Alice", age: 30)
        `Setter Tests`.nameSetter.over(&alice) { $0.uppercased() }
        #expect(alice == `Setter Tests`.User(name: "ALICE", age: 30))
    }

    @Test
    func `set with inout mutates in place`() {
        var alice = `Setter Tests`.User(name: "Alice", age: 30)
        `Setter Tests`.ageSetter.set(&alice, to: 99)
        #expect(alice == `Setter Tests`.User(name: "Alice", age: 99))
    }
}

@MainActor
extension `Setter Tests`.`Edge Case` {

    @Test
    func `setter on empty array is identity-shape`() {
        let result = `Setter Tests`.eachInArray.over([]) { $0 + 1 }
        #expect(result == [])
    }

    @Test
    func `setter on multi-element array transforms each`() {
        let result = `Setter Tests`.eachInArray.over([1, 2, 3]) { $0 * 10 }
        #expect(result == [10, 20, 30])
    }

    @Test
    func `setter on single-element behaves like singleton transform`() {
        let result = `Setter Tests`.eachInArray.over([42]) { $0 - 42 }
        #expect(result == [0])
    }
}

@MainActor
extension `Setter Tests`.Unit {

    @Test
    func `identity law: over with id is identity`() {

        let alice = `Setter Tests`.User(name: "Alice", age: 30)
        #expect(`Setter Tests`.nameSetter.over(alice) { $0 } == alice)
        #expect(`Setter Tests`.ageSetter.over(alice) { $0 } == alice)

        let array = [1, 2, 3]
        #expect(`Setter Tests`.eachInArray.over(array) { $0 } == array)
    }

    @Test
    func `composition law: sequential over equals composed transform`() {

        let alice = `Setter Tests`.User(name: "alice", age: 30)
        let f: @Sendable (String) -> String = { $0.uppercased() }
        let g: @Sendable (String) -> String = { $0 + "!" }

        let sequential = `Setter Tests`.nameSetter.over(
            `Setter Tests`.nameSetter.over(alice, f),
            g
        )
        let composed = `Setter Tests`.nameSetter.over(alice) { g(f($0)) }
        #expect(sequential == composed)
    }

    @Test
    func `The identity setter applies its transformation to the whole value`() {
        let identity = Optic<Int, Int, Int, Int>.Setter.identity
        #expect(identity.over(42) { $0 + 1 } == 43)
        #expect(identity.over(42) { $0 } == 42)
    }
}

@MainActor
extension `Setter Tests`.Unit {

    @Test
    func `Setter constructed from Lens behaves equivalently`() {
        let nameLens = Optic<`Setter Tests`.User, `Setter Tests`.User, String, String>.Lens(
            get: { $0.name },
            set: { `Setter Tests`.User(name: $1, age: $0.age) }
        )
        let setter = Optic.Setter(nameLens)
        let alice = `Setter Tests`.User(name: "Alice", age: 30)
        #expect(
            setter.over(alice) { $0.lowercased() } == nameLens.modify(alice) { $0.lowercased() }
        )
    }

    @Test
    func `Setter constructed from Isomorphism preserves transformation`() {
        let mirror = Optic<Int, Int, Int, Int>.Isomorphism(
            forward: { -$0 },
            backward: { -$0 }
        )
        let setter = Optic.Setter(mirror)

        #expect(setter.over(7) { $0 + 1 } == 6)
    }

    @Test
    func `Setter constructed from Prism applies only when extract succeeds`() {
        enum Either: Equatable, Sendable {
            case left(Int)
            case right(String)
        }
        let leftPrism = Optic<Either, Either, Int, Int>.Prism(
            embed: { .left($0) },
            extract: {
                guard case .left(let v) = $0 else { return nil }
                return v
            }
        )
        let setter = Optic.Setter(leftPrism)
        #expect(setter.over(.left(5)) { $0 + 1 } == .left(6))
        #expect(setter.over(.right("hi")) { $0 + 1 } == .right("hi"))
    }

    @Test
    func `Setter constructed from Traversal applies to all elements`() {
        let each = Optic<[Int], [Int], Int, Int>.Traversal(
            get: { $0 },
            modify: { array, f in array.map(f) }
        )
        let setter = Optic.Setter(each)
        #expect(setter.over([1, 2, 3]) { $0 * 2 } == [2, 4, 6])
    }
}

@MainActor
extension `Setter Tests`.Integration {

    @Test
    func `Setter composes with Setter via appending`() {
        struct Outer: Equatable, Sendable {
            var users: [`Setter Tests`.User]
        }

        let usersSetter = Optic<Outer, Outer, [`Setter Tests`.User], [`Setter Tests`.User]>.Setter(
            modify: { outer, f in Outer(users: f(outer.users)) }
        )
        let eachUser = Optic<[`Setter Tests`.User], [`Setter Tests`.User], `Setter Tests`.User, `Setter Tests`.User>.Setter(
            modify: { array, f in array.map(f) }
        )

        let composed = usersSetter.appending(eachUser)
        let outer = Outer(users: [
            `Setter Tests`.User(name: "Alice", age: 30),
            `Setter Tests`.User(name: "Bob", age: 25),
        ])
        let aged = composed.over(outer) { user in
            `Setter Tests`.User(name: user.name, age: user.age + 1)
        }
        #expect(
            aged
                == Outer(users: [
                    `Setter Tests`.User(name: "Alice", age: 31),
                    `Setter Tests`.User(name: "Bob", age: 26),
                ])
        )
    }

    @Test
    func `Setter composes with Setter via operator`() {
        struct Outer: Equatable, Sendable {
            var inner: Inner
        }
        struct Inner: Equatable, Sendable {
            var value: Int
        }

        let innerSetter = Optic<Outer, Outer, Inner, Inner>.Setter(
            modify: { outer, f in Outer(inner: f(outer.inner)) }
        )
        let valueSetter = Optic<Inner, Inner, Int, Int>.Setter(
            modify: { inner, f in Inner(value: f(inner.value)) }
        )
        let composed = innerSetter.appending(valueSetter)

        let outer = Outer(inner: Inner(value: 10))
        #expect(composed.over(outer) { $0 * 2 } == Outer(inner: Inner(value: 20)))
    }

    @Test
    func `a Lens composes with a Setter once it is converted to one`() {
        struct Outer: Equatable, Sendable {
            var inner: Int
        }
        let innerLens = Optic<Outer, Outer, Int, Int>.Lens(
            get: { $0.inner },
            set: { Outer(inner: $1) }
        )
        let doublingSetter = Optic<Int, Int, Int, Int>.Setter(
            modify: { value, f in f(value) }
        )
        let composed = Optic<Outer, Outer, Int, Int>.Setter(innerLens).appending(doublingSetter)
        #expect(composed.over(Outer(inner: 5)) { $0 * 2 } == Outer(inner: 10))
    }
}
