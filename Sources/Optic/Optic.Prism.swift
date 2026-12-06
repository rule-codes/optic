public import Either

extension Optic
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    @dynamicMemberLookup
    public struct Prism {
        public var match: (consuming Source) -> Either<Target, Focus>
        public var embed: (consuming Replacement) -> Target

        public init(
            match: @escaping (consuming Source) -> Either<Target, Focus>,
            embed: @escaping (consuming Replacement) -> Target
        ) {
            self.match = match
            self.embed = embed
        }
    }
}

extension Optic.Prism
where
    Source == Target,
    Source: Copyable & Escapable,
    Focus == Replacement
{
    public init(
        embed: @escaping (Replacement) -> Target,
        extract: @escaping (Source) -> Focus?
    ) {
        self.init(
            match: { source in
                if let focus = extract(source) {
                    return .right(focus)
                }
                return .left(source)
            },
            embed: embed
        )
    }
}

extension Optic.Prism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable,
    Focus: ~Copyable,
    Replacement: ~Copyable & ~Escapable
{
    public func matches(_ source: consuming Source) -> Bool {
        let result = match(source)
        switch consume result {
        case .left: return false
        case .right: return true
        }
    }

    public func extract(_ source: consuming Source) -> Focus? {
        let result = match(source)
        switch consume result {
        case .left: return nil
        case .right(let focus): return focus
        }
    }
}

extension Optic.Prism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable,
    Focus: ~Copyable,
    Replacement: ~Copyable
{
    public func map(
        _ source: consuming Source,
        _ transform: (consuming Focus) -> Replacement
    ) -> Target {
        let result = match(source)
        switch consume result {
        case .left(let target): return target
        case .right(let focus): return embed(transform(focus))
        }
    }
}

extension Optic.Prism
where
    Source == Target,
    Target: Copyable,
    Focus == Replacement,
    Focus: Copyable
{
    public func modify(_ source: consuming Source, _ transform: (Focus) -> Focus) -> Target {
        map(source, transform)
    }

    public func modify(_ source: inout Source, _ transform: (inout Focus) -> Void) {
        source = map(source) { focus in
            var focus = focus
            transform(&focus)
            return focus
        }
    }
}

extension Optic.Prism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & Escapable
{
    public static func composing<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ first: Self,
        _ second: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Prism {
        .init(
            match: { source in
                let outer = first.match(source)
                switch consume outer {
                case .left(let target):
                    return .left(target)

                case .right(let focus):
                    let inner = second.match(focus)
                    switch consume inner {
                    case .left(let replacement):
                        return .left(first.embed(replacement))

                    case .right(let nextFocus):
                        return .right(nextFocus)
                    }
                }
            },
            embed: { first.embed(second.embed($0)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Prism {
        Self.composing(self, next)
    }
}

extension Optic.Prism
where
    Source == Target,
    Target == Focus,
    Focus == Replacement,
    Source: ~Copyable & Escapable
{
    public static var identity: Self {
        .init(match: { .right($0) }, embed: { $0 })
    }
}

extension Optic.Prism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public init(_ isomorphism: Optic<Source, Target, Focus, Replacement>.Isomorphism) {
        self.init(
            match: { .right(isomorphism.forward($0)) },
            embed: isomorphism.backward
        )
    }
}

extension Optic.Prism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & Escapable
{
    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Prism {
        appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism(next))
    }

    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        Optic<Source, Target, Focus, Replacement>.Affine(self)
            .appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine(next))
    }
}
