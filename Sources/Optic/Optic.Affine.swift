public import Either

extension Optic
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public struct Affine {
        public var decompose:
            (consuming Source) -> Either<
                Target,
                (
                    focus: Focus,
                    reconstruct: (consuming Replacement) -> Target
                )
            >

        public init(
            decompose:
                @escaping (consuming Source) -> Either<
                    Target,
                    (
                        focus: Focus,
                        reconstruct: (consuming Replacement) -> Target
                    )
                >
        ) {
            self.decompose = decompose
        }
    }
}

extension Optic.Affine
where
    Source == Target,
    Source: Copyable & Escapable,
    Focus == Replacement
{
    public init(
        extract: @escaping (Source) -> Focus?,
        set: @escaping (Source, Replacement) -> Target
    ) {
        self.init { source in
            if let focus = extract(source) {
                return .right(
                    (
                        focus: focus,
                        reconstruct: { replacement in set(source, replacement) }
                    )
                )
            }
            return .left(source)
        }
    }
}

extension Optic.Affine
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,

    Replacement: ~Copyable & Escapable
{
    public func map(
        _ source: consuming Source,
        _ transform: (consuming Focus) -> Replacement
    ) -> Target {
        let decomposition = decompose(source)
        switch consume decomposition {
        case .left(let target):
            return target

        case .right((let focus, let reconstruct)):
            return reconstruct(transform(focus))
        }
    }

    public func set(
        _ source: consuming Source,
        _ replacement: Replacement
    ) -> Target
    where Replacement: Copyable {
        map(source) { _ in replacement }
    }
}

extension Optic.Affine {
    public func isPresent(_ source: consuming Source) -> Bool {
        let decomposition = decompose(source)
        switch consume decomposition {
        case .left: return false
        case .right: return true
        }
    }

    public func extract(_ source: consuming Source) -> Focus? {
        let decomposition = decompose(source)
        switch consume decomposition {
        case .left: return nil
        case .right((let focus, _)): return focus
        }
    }
}

extension Optic.Affine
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

extension Optic.Affine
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
        _ second: Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        .init { source in
            let outer = first.decompose(source)
            switch consume outer {
            case .left(let target):
                return .left(target)

            case .right((let focus, let reconstruct)):
                let inner = second.decompose(focus)
                switch consume inner {
                case .left(let replacement):
                    return .left(reconstruct(replacement))

                case .right((let nextFocus, let nextReconstruct)):
                    return .right(
                        (
                            focus: nextFocus,
                            reconstruct: { replacement in
                                reconstruct(nextReconstruct(replacement))
                            }
                        )
                    )
                }
            }
        }
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        Self.composing(self, next)
    }
}

extension Optic.Affine
where
    Source == Target,
    Target == Focus,
    Focus == Replacement
{
    public static var identity: Self {
        .init { source in
            .right((focus: source, reconstruct: { $0 }))
        }
    }
}

extension Optic.Affine
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public init(_ isomorphism: Optic<Source, Target, Focus, Replacement>.Isomorphism) {
        self.init { source in
            .right(
                (
                    focus: isomorphism.forward(source),
                    reconstruct: isomorphism.backward
                )
            )
        }
    }

    public init(_ lens: Optic<Source, Target, Focus, Replacement>.Lens) {
        self.init { .right(lens.decompose($0)) }
    }

    public init(_ prism: Optic<Source, Target, Focus, Replacement>.Prism) {
        self.init { source in
            let result = prism.match(source)
            switch consume result {
            case .left(let target):
                return .left(target)

            case .right(let focus):
                return .right((focus: focus, reconstruct: prism.embed))
            }
        }
    }
}

extension Optic.Affine
where Replacement: Escapable {
    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine(next))
    }

    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine(next))
    }

    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine(next))
    }
}
