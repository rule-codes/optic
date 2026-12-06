import Either

extension Optic
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public struct Lens {
        public var decompose:
            (consuming Source) -> (
                focus: Focus,
                reconstruct: (consuming Replacement) -> Target
            )

        public init(
            decompose:
                @escaping (consuming Source) -> (
                    focus: Focus,
                    reconstruct: (consuming Replacement) -> Target
                )
        ) {
            self.decompose = decompose
        }
    }
}

extension Optic.Lens
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public func get(_ source: consuming Source) -> Focus {
        decompose(source).focus
    }

    public func set(
        _ source: consuming Source,
        _ replacement: consuming Replacement
    ) -> Target {
        decompose(source).reconstruct(replacement)
    }
}

extension Optic.Lens
where
    Source == Target,
    Source: Copyable & Escapable,
    Focus == Replacement
{
    public init(
        get: @escaping (Source) -> Focus,
        set: @escaping (Source, Replacement) -> Target
    ) {
        self.init { source in
            (
                focus: get(source),
                reconstruct: { replacement in set(source, replacement) }
            )
        }
    }
}

extension Optic.Lens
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
        let (focus, reconstruct) = decompose(source)
        return reconstruct(transform(focus))
    }
}

extension Optic.Lens
where
    Source == Target,
    Target: Copyable,
    Focus == Replacement,
    Focus: Copyable
{
    public func modify(_ source: consuming Source, _ transform: (Focus) -> Focus) -> Target {
        map(source, transform)
    }

    public func modify(_ source: inout Source, _ transform: (Focus) -> Focus) {
        source = map(source, transform)
    }
}

extension Optic.Lens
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
        _ second: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Lens {
        .init { source in
            let (focus, reconstruct) = first.decompose(source)
            let (nextFocus, nextReconstruct) = second.decompose(focus)
            return (
                focus: nextFocus,
                reconstruct: { replacement in
                    reconstruct(nextReconstruct(replacement))
                }
            )
        }
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Lens {
        Self.composing(self, next)
    }
}

extension Optic.Lens
where
    Source == Target,
    Target == Focus,
    Focus == Replacement
{
    public static var identity: Self {
        .init { source in
            (focus: source, reconstruct: { $0 })
        }
    }
}

extension Optic.Lens
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public init(_ isomorphism: Optic<Source, Target, Focus, Replacement>.Isomorphism) {
        self.init { source in
            (
                focus: isomorphism.forward(source),
                reconstruct: isomorphism.backward
            )
        }
    }
}

extension Optic.Lens
where Replacement: Escapable {
    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Lens {
        appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens(next))
    }

    public func appending<
        NextFocus: Copyable & Escapable,
        NextReplacement: Copyable & Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        Optic<Source, Target, Focus, Replacement>.Affine(self)
            .appending(Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine(next))
    }
}
