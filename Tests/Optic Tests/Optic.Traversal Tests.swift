import Testing

@testable import Optic

@MainActor
extension `Traversal Tests`.Unit {

    @Test
    func `get extracts all focused values`() {
        let each: Optic<[Int], [Int], Int, Int>.Traversal = .each

        #expect(each.get([1, 2, 3]) == [1, 2, 3])
        #expect(each.get([]) == [])
    }

    @Test
    func `modify transforms all focused values`() {
        let each: Optic<[Int], [Int], Int, Int>.Traversal = .each

        let result = each.modify([1, 2, 3]) { $0 * 2 }
        #expect(result == [2, 4, 6])
    }

    @Test
    func `composing chains two traversals`() {
        let outerEach: Optic<[[Int]], [[Int]], [Int], [Int]>.Traversal = .each
        let innerEach: Optic<[Int], [Int], Int, Int>.Traversal = .each

        let composed = Optic.Traversal.composing(outerEach, innerEach)

        let nested = [[1, 2], [3, 4, 5]]
        #expect(composed.get(nested) == [1, 2, 3, 4, 5])

        let result = composed.modify(nested) { $0 * 10 }
        #expect(result == [[10, 20], [30, 40, 50]])
    }

    @Test
    func `appending chains traversals`() {
        let outerEach: Optic<[[Int]], [[Int]], [Int], [Int]>.Traversal = .each
        let innerEach: Optic<[Int], [Int], Int, Int>.Traversal = .each

        let composed = outerEach.appending(innerEach)

        let nested = [[1, 2], [3, 4, 5]]
        #expect(composed.get(nested) == [1, 2, 3, 4, 5])

        let result = composed.modify(nested) { $0 * 10 }
        #expect(result == [[10, 20], [30, 40, 50]])
    }

    @Test
    func `identity focuses on the single whole value`() {
        let id: Optic<Int, Int, Int, Int>.Traversal = .identity

        #expect(id.get(42) == [42])
        #expect(id.modify(42) { $0 * 2 } == 84)
    }

    @Test
    func `set sets all focused values to the same value`() {
        let each: Optic<[Int], [Int], Int, Int>.Traversal = .each

        let result = each.set([1, 2, 3], 99)
        #expect(result == [99, 99, 99])
    }

    @Test
    func `get returns one focus for each element`() {
        let each: Optic<[Int], [Int], Int, Int>.Traversal = .each

        #expect(each.get([1, 2, 3]).count == 3)
        #expect(each.get([]).isEmpty)
    }

    @Test
    func `isEmpty returns true when no focused elements`() {
        let each: Optic<[Int], [Int], Int, Int>.Traversal = .each

        #expect(each.isEmpty([1, 2, 3]) == false)
        #expect(each.isEmpty([]) == true)
    }

    @Test
    func `each focuses on all array elements`() {
        let each: Optic<[String], [String], String, String>.Traversal = .each

        #expect(each.get(["a", "b", "c"]) == ["a", "b", "c"])
        #expect(each.modify(["a", "b", "c"]) { $0.uppercased() } == ["A", "B", "C"])
    }

    @Test
    func `Traversal construction preserves the source affine focus behavior`() {
        let firstAffine = Optic<[Int], [Int], Int, Int>.Affine(
            extract: { $0.first },
            set: { array, value in
                guard !array.isEmpty else { return array }
                var copy = array
                copy[0] = value
                return copy
            }
        )

        let traversal = Optic.Traversal(firstAffine)

        #expect(traversal.get([1, 2, 3]) == [1])
        #expect(traversal.get([]) == [])
        #expect(traversal.modify([1, 2, 3]) { $0 * 10 } == [10, 2, 3])
        #expect(traversal.modify([]) { $0 * 10 } == [])
    }

    @Test
    func `Traversal construction preserves the source lens focus behavior`() {
        struct Point: Equatable, Sendable {
            var x: Int
            var y: Int
        }

        let xLens = Optic<Point, Point, Int, Int>.Lens(
            get: { $0.x },
            set: { Point(x: $1, y: $0.y) }
        )

        let traversal = Optic.Traversal(xLens)

        let point = Point(x: 10, y: 20)
        #expect(traversal.get(point) == [10])
        #expect(traversal.modify(point) { $0 * 2 } == Point(x: 20, y: 20))
    }

    @Test
    func `Traversal construction preserves the source prism focus behavior`() {
        let somePrism = Optic<Int?, Int?, Int, Int>.Prism(
            embed: { $0 },
            extract: { $0 }
        )

        let traversal = Optic.Traversal(somePrism)

        #expect(traversal.get(42) == [42])
        #expect(traversal.get(nil) == [])
        #expect(traversal.modify(42) { $0 * 2 } == 84)
        #expect(traversal.modify(nil) { $0 * 2 } == nil)
    }

    @Test
    func `Traversal construction preserves the source isomorphism focus behavior`() {
        let iso = Optic<[Int], [Int], [Int], [Int]>.Isomorphism(
            forward: { $0.reversed() },
            backward: { $0.reversed() }
        )

        let traversal = Optic.Traversal(iso)

        #expect(traversal.get([1, 2, 3]) == [[3, 2, 1]])

        #expect(traversal.modify([1, 2, 3]) { $0.map { $0 * 2 } } == [2, 4, 6])
    }

    @Test
    func `Composed traversals modify every word in nested arrays`() {
        struct Document: Equatable, Sendable {
            var sections: [[String]]
        }

        let sectionsLens = Optic<Document, Document, [[String]], [[String]]>.Lens(
            get: { $0.sections },
            set: { Document(sections: $1) }
        )

        let outerEach: Optic<[[String]], [[String]], [String], [String]>.Traversal = .each
        let innerEach: Optic<[String], [String], String, String>.Traversal = .each

        let allWords = Optic.Traversal(sectionsLens)
            .appending(outerEach)
            .appending(innerEach)

        let doc = Document(sections: [["hello", "world"], ["foo", "bar"]])

        #expect(allWords.get(doc) == ["hello", "world", "foo", "bar"])

        let uppercased = allWords.modify(doc) { $0.uppercased() }
        #expect(uppercased.sections == [["HELLO", "WORLD"], ["FOO", "BAR"]])
    }
}

@Suite
struct `Traversal Tests` {
    @Suite struct Unit {}
}
