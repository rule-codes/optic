import Optic
import Testing

extension `Sendable Tests`.Integration {
    struct Token: ~Copyable {
        var value: Int
    }

    enum Inner: ~Copyable {
        case token(Token)
        case none
    }

    enum Outer: ~Copyable {
        case inner(Inner)
        case other
    }

    struct Leaf: Equatable, Sendable { var count: Int }
    struct Branch: Equatable, Sendable { var leaf: Leaf }
    struct Root: Equatable, Sendable { var branch: Branch }

    static let inner = Optic<Outer, Outer, Inner, Inner>.Prism.Sendable(
        embed: { .inner($0) },
        extract: { outer in
            switch consume outer {
            case .inner(let inner): inner
            case .other: nil
            }
        }
    )

    static let token = Optic<Inner, Inner, Token, Token>.Prism.Sendable(
        embed: { .token($0) },
        extract: { inner in
            switch consume inner {
            case .token(let token): token
            case .none: nil
            }
        }
    )

    static let value = Optic<Token, Token, Token, Token>.Prism.Sendable(
        embed: { Token(value: $0.value + 1) },
        extract: { $0.value > 0 ? Token(value: $0.value - 1) : nil }
    )

    static func missing<Value: ~Copyable>(_ value: consuming Value?) -> Bool {
        switch consume value {
        case .none: true
        case .some: false
        }
    }

    static func value(_ token: consuming Token?) -> Int? {
        switch consume token {
        case .none: nil
        case .some(let token): token.value
        }
    }

    static let branch = Optic<Root, Root, Branch, Branch>.Lens.Sendable(
        get: { $0.branch },
        set: { root, branch in
            var root = root
            root.branch = branch
            return root
        }
    )
    static let leaf = Optic<Branch, Branch, Leaf, Leaf>.Lens.Sendable(
        get: { $0.leaf },
        set: { branch, leaf in
            var branch = branch
            branch.leaf = leaf
            return branch
        }
    )
    static let count = Optic<Leaf, Leaf, Int, Int>.Lens.Sendable(
        get: { $0.count },
        set: { leaf, count in
            var leaf = leaf
            leaf.count = count
            return leaf
        }
    )
}

extension `Sendable Tests`.Integration {
    @Test
    func `A composed prism embeds through both and extracts what it embedded, for values that cannot be copied`() {
        let prism = Self.inner.appending(Self.token)
        let round = Self.value(prism.extract(prism.embed(Token(value: 7))))
        #expect(round == 7)
        do {
            let missing = Self.missing(prism.extract(.other))
            #expect(missing)
        }
        do {
            let missing = Self.missing(prism.extract(.inner(.none)))
            #expect(missing)
        }
    }

    @Test
    func `The identity prism is a left and a right unit of composition`() {
        let left = Optic<Outer, Outer, Outer, Outer>.Prism.Sendable.identity.appending(Self.inner)
        let right = Self.inner.appending(.identity)
        do {
            let missing = Self.missing(left.extract(left.embed(.none)))
            #expect(!missing)
        }
        do {
            let missing = Self.missing(right.extract(right.embed(.none)))
            #expect(!missing)
        }
        do {
            let missing = Self.missing(left.extract(.other))
            #expect(missing)
        }
        do {
            let missing = Self.missing(right.extract(.other))
            #expect(missing)
        }
    }

    @Test
    func `Composition of prisms is associative`() {
        let first = Self.inner.appending(Self.token).appending(Self.value)
        let second = Self.inner.appending(Self.token.appending(Self.value))
        let one = Self.value(first.extract(first.embed(Token(value: 3))))
        #expect(one == 3)
        let two = Self.value(second.extract(second.embed(Token(value: 3))))
        #expect(two == 3)
        let three = Self.value(first.extract(.inner(.token(Token(value: 5)))))
        let four = Self.value(second.extract(.inner(.token(Token(value: 5)))))
        #expect(three == four)
        #expect(three == 4)
        do {
            let missing = Self.missing(first.extract(.inner(.token(Token(value: 0)))))
            #expect(missing)
        }
        do {
            let missing = Self.missing(second.extract(.inner(.token(Token(value: 0)))))
            #expect(missing)
        }
    }

    @Test
    func `A composed lens gets and sets through both`() {
        let lens = Self.branch.appending(Self.leaf).appending(Self.count)
        let root = Root(branch: Branch(leaf: Leaf(count: 1)))
        #expect(lens.get(root) == 1)
        #expect(lens.set(root, 9) == Root(branch: Branch(leaf: Leaf(count: 9))))
        #expect(lens.get(lens.set(root, 9)) == 9)
        #expect(lens.set(root, lens.get(root)) == root)
    }

    @Test
    func `The identity lens is a unit and composition of lenses is associative`() {
        let root = Root(branch: Branch(leaf: Leaf(count: 1)))
        let first = Self.branch.appending(Self.leaf).appending(Self.count)
        let second = Self.branch.appending(Self.leaf.appending(Self.count))
        #expect(first.get(root) == second.get(root))
        #expect(first.set(root, 4) == second.set(root, 4))
        let left = Optic<Root, Root, Root, Root>.Lens.Sendable.identity.appending(Self.branch)
        let right = Self.branch.appending(.identity)
        #expect(left.get(root) == Self.branch.get(root))
        #expect(right.set(root, Branch(leaf: Leaf(count: 2))) == Self.branch.set(root, Branch(leaf: Leaf(count: 2))))
    }

    @Test
    func `A sendable lens as a lens gets and sets the same`() {
        let lens = Optic<Root, Root, Branch, Branch>.Lens(Self.branch)
        let root = Root(branch: Branch(leaf: Leaf(count: 1)))
        let branch = Branch(leaf: Leaf(count: 2))
        #expect(lens.get(root) == Self.branch.get(root))
        #expect(lens.set(root, branch) == Self.branch.set(root, branch))
    }

    @Test
    func `A sendable prism as a prism embeds and extracts the same`() {
        let number = Optic<Int?, Int?, Int, Int>.Prism.Sendable(embed: { $0 }, extract: { $0 })
        let prism = Optic<Int?, Int?, Int, Int>.Prism(number)
        #expect(prism.extract(prism.embed(7)) == 7)
        #expect(prism.extract(nil) == nil)
    }
}

@Suite
struct `Sendable Tests` {
    @Suite struct Integration {}
}
