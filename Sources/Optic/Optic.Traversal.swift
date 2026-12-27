import Either

extension Optic
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,

    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    public struct Traversal {
        public var decompose: (consuming Source) -> Bazaar

        public init(
            decompose: @escaping (consuming Source) -> Bazaar
        ) {
            self.decompose = decompose
        }
    }
}

extension Optic.Traversal
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    public func map(
        _ source: consuming Source,
        _ transform: (consuming Focus) -> Replacement
    ) -> Target {
        decompose(source).map(transform)
    }
}

extension Optic.Traversal {
    public static func composing<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ first: Self,
        _ second: Optic<Focus, Replacement, NextFocus, NextReplacement>.Traversal
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Traversal {
        .init { source in
            let outer = first.decompose(source)
            return .init(
                focuses: outer.focuses.flatMap { second.decompose($0).focuses },
                map: { _, transform in outer.map { second.map($0, transform) } }
            )
        }
    }

    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Traversal
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Traversal {
        Self.composing(self, next)
    }

    public func get(_ source: consuming Source) -> [Focus] {
        decompose(source).focuses
    }

    public func isEmpty(_ source: consuming Source) -> Bool {
        get(source).isEmpty
    }

    public func set(
        _ source: consuming Source,
        _ replacement: Replacement
    ) -> Target {
        map(source) { _ in replacement }
    }
}

extension Optic.Traversal
where
    Source == [Focus],
    Target == [Replacement]
{
    public static var each: Self {
        .init { source in
            .init(focuses: source, map: { $0.map($1) })
        }
    }
}

extension Optic.Traversal
where
    Source == Target,
    Target == Focus,
    Focus == Replacement
{
    public static var identity: Self {
        .init { source in
            .init(focuses: [source], map: { $1(source) })
        }
    }
}

extension Optic.Traversal {
    public init(_ isomorphism: Optic<Source, Target, Focus, Replacement>.Isomorphism) {
        self.init { source in
            let focus = isomorphism.forward(source)
            return .init(focuses: [focus], map: { isomorphism.backward($1(focus)) })
        }
    }

    public init(_ lens: Optic<Source, Target, Focus, Replacement>.Lens) {
        self.init { source in
            let (focus, reconstruct) = lens.decompose(source)
            return .init(focuses: [focus], map: { reconstruct($1(focus)) })
        }
    }
}

extension Optic.Traversal
where Target: Copyable {
    public init(_ prism: Optic<Source, Target, Focus, Replacement>.Prism) {
        self.init { source in
            let result = prism.match(source)
            switch result {
            case .left(let target):
                return .init(focuses: [], map: { _, _ in target })

            case .right(let focus):
                return .init(focuses: [focus], map: { prism.embed($1(focus)) })
            }
        }
    }

    public init(_ affine: Optic<Source, Target, Focus, Replacement>.Affine) {
        self.init { source in
            let decomposition = affine.decompose(source)
            switch decomposition {
            case .left(let target):
                return .init(focuses: [], map: { _, _ in target })

            case .right((let focus, let reconstruct)):
                return .init(focuses: [focus], map: { reconstruct($1(focus)) })
            }
        }
    }
}

extension Optic.Traversal
where
    Source == Target,
    Source: Copyable,
    Focus == Replacement
{
    public init(
        get: @escaping (Source) -> [Focus],
        modify: @escaping (Source, (Focus) -> Focus) -> Source
    ) {
        self.init { source in
            .init(
                focuses: get(source),
                map: { _, transform in modify(source) { transform($0) } }
            )
        }
    }
}

extension Optic.Traversal
where
    Source == Target,
    Source: Copyable,
    Focus == Replacement
{
    public func modify(
        _ source: consuming Source,
        _ transform: (Focus) -> Focus
    ) -> Target {
        map(source, transform)
    }
}
