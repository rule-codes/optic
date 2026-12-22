import Either
import Optic
import Testing

private struct AdapterBox<Value: Equatable>: Equatable {
    var value: Value
}

private enum FirstFailure: Swift.Error, Equatable {
    case forward
    case backward
}

private enum SecondFailure: Swift.Error, Equatable {
    case forward
    case backward
}

private func fallibleForward(_ value: Int) throws(FirstFailure) -> String {
    guard value >= 0 else { throw .forward }
    return String(value)
}

private func fallibleBackward(_ value: Int) throws(SecondFailure) -> String {
    guard value >= 0 else { throw .backward }
    return String(value)
}

extension `Adapter Tests`.Unit {
    fileprivate var adapter: Optic<AdapterBox<Int>, AdapterBox<String>, Int, String>.Adapter<Never, Never> {
        .init(
            forward: { $0.value },
            backward: { AdapterBox(value: $0) }
        )
    }

    @Test
    fileprivate func `forward reads the source focus`() {
        #expect(adapter.forward(AdapterBox(value: 42)) == 42)
    }

    @Test
    fileprivate func `backward constructs the target from its replacement`() {
        #expect(adapter.backward("forty-two") == AdapterBox(value: "forty-two"))
    }

    @Test
    fileprivate func `Never is inferred independently for total directions`() {
        let total = Optic<Int, Int, String, String>.Adapter(
            forward: String.init,
            backward: { Int($0)! }
        )
        let exact: Optic<Int, Int, String, String>.Adapter<Never, Never> = total

        #expect(exact.forward(42) == "42")
        #expect(exact.backward("42") == 42)
    }

    @Test
    fileprivate func `one directional failure does not pollute the total direction`() throws {
        let forwardOnly = Optic<Int, Int, String, String>.Adapter(
            forward: fallibleForward,
            backward: { Int($0)! }
        )
        let backwardOnly = Optic<String, String, Int, Int>.Adapter(
            forward: { Int($0)! },
            backward: fallibleBackward
        )
        let exactForward: Optic<Int, Int, String, String>.Adapter<FirstFailure, Never> =
            forwardOnly
        let exactBackward: Optic<String, String, Int, Int>.Adapter<Never, SecondFailure> =
            backwardOnly

        #expect(try exactForward.forward(42) == "42")
        #expect(exactForward.backward("42") == 42)
        #expect(exactBackward.forward("42") == 42)
        #expect(try exactBackward.backward(42) == "42")
    }

    @Test
    fileprivate func `Adapter composition normalizes Never on both axes`() throws {
        let first = Optic<Int, Int, String, String>.Adapter(
            forward: String.init,
            backward: { Int($0)! }
        )
        let second = Optic<String, String, Int, Int>.Adapter(
            forward: { value throws(SecondFailure) in
                guard let value = Int(value) else { throw .forward }
                return value
            },
            backward: { String($0) }
        )
        let composed: Optic<Int, Int, Int, Int>.Adapter<SecondFailure, Never> =
            first.appending(second)

        #expect(try composed.forward(42) == 42)
        #expect(composed.backward(42) == 42)
    }

    @Test
    fileprivate func `Adapter composition tags failures by optic origin`() {
        let first = Optic<Int, Int, String, String>
            .Adapter<FirstFailure, FirstFailure>(
                forward: { value throws(FirstFailure) in
                    guard value >= 0 else { throw FirstFailure.forward }
                    return String(value)
                },
                backward: { value throws(FirstFailure) in
                    guard value != "first" else { throw FirstFailure.backward }
                    return Int(value)!
                }
            )
        let second = Optic<String, String, Double, String>
            .Adapter<SecondFailure, SecondFailure>(
                forward: { value throws(SecondFailure) in
                    guard value != "second" else { throw SecondFailure.forward }
                    return Double(value)!
                },
                backward: { value throws(SecondFailure) in
                    guard value != "second" else { throw SecondFailure.backward }
                    return value
                }
            )
        let composed:
            Optic<Int, Int, Double, String>.Adapter<
                Either<FirstFailure, SecondFailure>,
                Either<FirstFailure, SecondFailure>
            > = first.appending(second)

        do throws(Either<FirstFailure, SecondFailure>) {
            _ = try composed.forward(-1)
            Issue.record("Expected the first forward arrow to fail")
        } catch {
            guard case .left(.forward) = error else {
                Issue.record("Expected a first-origin forward failure")
                return
            }
        }
        do throws(Either<FirstFailure, SecondFailure>) {
            _ = try composed.forward(0)
        } catch {
            Issue.record("Expected a successful composed forward arrow: \(error)")
        }
        do throws(Either<FirstFailure, SecondFailure>) {
            _ = try composed.backward("second")
            Issue.record("Expected the second backward arrow to fail")
        } catch {
            guard case .right(.backward) = error else {
                Issue.record("Expected a second-origin backward failure")
                return
            }
        }
        do throws(Either<FirstFailure, SecondFailure>) {
            _ = try composed.backward("first")
            Issue.record("Expected the first backward arrow to fail")
        } catch {
            guard case .left(.backward) = error else {
                Issue.record("Expected a first-origin backward failure")
                return
            }
        }
    }

    @Test
    fileprivate func `a composition stops at the first failure`() {
        var reached: [String] = []
        let first = Optic<Int, Int, Int, Int>.Adapter<FirstFailure, FirstFailure>(
            forward: { _ throws(FirstFailure) in
                reached.append("first forward")
                throw .forward
            },
            backward: { value throws(FirstFailure) in
                reached.append("first backward")
                return value
            }
        )
        let second = Optic<Int, Int, Int, Int>.Adapter<SecondFailure, SecondFailure>(
            forward: { value throws(SecondFailure) in
                reached.append("second forward")
                return value
            },
            backward: { _ throws(SecondFailure) in
                reached.append("second backward")
                throw .backward
            }
        )
        let adapter = first.appending(second)
        let partial = Optic<Int, Int, Int, Int>.Isomorphism.Partial(forward: first.forward, backward: first.backward)
            .appending(Optic<Int, Int, Int, Int>.Isomorphism.Partial(forward: second.forward, backward: second.backward))

        #expect(throws: Either<FirstFailure, SecondFailure>.left(.forward)) { try adapter.forward(1) }
        #expect(throws: Either<FirstFailure, SecondFailure>.right(.backward)) { try adapter.backward(1) }
        #expect(throws: Either<FirstFailure, SecondFailure>.left(.forward)) { try partial.forward(1) }
        #expect(throws: Either<FirstFailure, SecondFailure>.right(.backward)) { try partial.backward(1) }
        #expect(reached == Array(repeating: ["first forward", "second backward"], count: 2).flatMap { $0 })
    }

    @Test
    fileprivate func `Isomorphism weakens and composes without adding failures`() throws {
        let isomorphism = Optic<Int, Int, String, String>.Isomorphism(
            forward: String.init,
            backward: { Int($0)! }
        )
        let adapter: Optic<Int, Int, String, String>.Adapter<Never, Never> =
            isomorphism.adapter
        let fallible = Optic<String, String, Int, Int>.Adapter(
            forward: { value throws(SecondFailure) in
                guard let value = Int(value) else { throw .forward }
                return value
            },
            backward: { String($0) }
        )
        let composed: Optic<Int, Int, Int, Int>.Adapter<SecondFailure, Never> =
            isomorphism.adapter.appending(fallible)

        #expect(adapter.forward(42) == "42")
        #expect(try composed.forward(42) == 42)
        #expect(composed.backward(42) == 42)
    }
}

@Suite
struct `Adapter Tests` {
    @Suite struct Unit {}
}
