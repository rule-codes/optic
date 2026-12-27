import Optic
import Testing

private struct Inventory<Value>: Equatable, Sendable where Value: Equatable & Sendable {
    var values: [Value]
    var label: String
}

extension `Traversal Tests`.Unit {
    fileprivate var traversal: Optic<Inventory<Int>, Inventory<String>, Int, String>.Traversal {
        .init(
            decompose: { source in
                .init(
                    focuses: source.values,
                    map: { focuses, transform in Inventory<String>(values: focuses.map(transform), label: source.label) }
                )
            }
        )
    }

    @Test
    fileprivate func `bazaar preserves focus order`() {
        let source = Inventory(values: [1, 2, 3], label: "numbers")
        #expect(traversal.decompose(source).focuses == [1, 2, 3])
    }

    @Test
    fileprivate func `mapping changes focus and structure types`() {
        let source = Inventory(values: [1, 2, 3], label: "numbers")
        let target = traversal.map(source) { "value=\($0)" }
        #expect(
            target
                == Inventory(
                    values: ["value=1", "value=2", "value=3"],
                    label: "numbers"
                )
        )
    }

    @Test
    fileprivate func `empty focus collection reconstructs the same outer shape`() {
        let source = Inventory<Int>(values: [], label: "empty")
        #expect(traversal.map(source) { "\($0)" } == Inventory(values: [], label: "empty"))
    }

    @Test
    fileprivate func `mapping gives what the given modify gives, also where it skips a focus`() {
        let last = Optic<[Int], [Int], Int, Int>.Traversal(
            get: { $0 },
            modify: { source, transform in source.dropLast() + source.suffix(1).map(transform) }
        )
        #expect(last.map([1, 2]) { $0 + 1 } == [1, 3])
        #expect(last.appending(.identity).map([1, 2]) { $0 + 1 } == [1, 3])
    }

    @Test
    fileprivate func `a composed traversal hands each focus to the transform once and in order`() {
        let words = Optic<[[Int]], [[Int]], [Int], [Int]>.Traversal.each.appending(.each)
        var seen: [Int] = []
        let result = words.map([[1, 2], [], [3]]) { focus in
            seen.append(focus)
            return seen.count * 10
        }
        #expect(seen == [1, 2, 3])
        #expect(result == [[10, 20], [], [30]])
    }
}
