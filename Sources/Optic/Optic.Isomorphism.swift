import Either

extension Optic
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public struct Isomorphism {
        public var forward: (consuming Source) -> Focus
        public var backward: (consuming Replacement) -> Target

        public init(
            forward: @escaping (consuming Source) -> Focus,
            backward: @escaping (consuming Replacement) -> Target
        ) {
            self.forward = forward
            self.backward = backward
        }
    }
}

extension Optic.Isomorphism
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
        backward(transform(forward(source)))
    }
}

extension Optic.Isomorphism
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

extension Optic.Isomorphism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    public var reversed: Optic<Replacement, Focus, Target, Source>.Isomorphism {
        .init(forward: backward, backward: forward)
    }
}

extension Optic.Isomorphism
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
        _ second: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Isomorphism {
        .init(
            forward: { second.forward(first.forward($0)) },
            backward: { first.backward(second.backward($0)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Isomorphism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Isomorphism {
        Self.composing(self, next)
    }
}

extension Optic.Isomorphism
where
    Source == Target,
    Target == Focus,
    Focus == Replacement,
    Source: ~Copyable & Escapable
{
    public static var identity: Self {
        .init(forward: { $0 }, backward: { $0 })
    }
}

extension Optic.Isomorphism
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
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Lens {
        Optic<Source, Target, Focus, Replacement>.Lens(self).appending(next)
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Prism
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Prism {
        Optic<Source, Target, Focus, Replacement>.Prism(self).appending(next)
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Affine
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Affine {
        Optic<Source, Target, Focus, Replacement>.Affine(self).appending(next)
    }
}

extension Optic.Isomorphism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{

    public var adapter:
        Optic<Source, Target, Focus, Replacement>
            .Adapter<Never, Never>
    {
        .init(forward: forward, backward: backward)
    }
}

extension Optic.Isomorphism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & Escapable
{
    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        ForwardFailure: Swift::Error,
        BackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<ForwardFailure, BackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<ForwardFailure, BackwardFailure>
    {
        adapter.appending(next)
    }
}

extension Optic.Isomorphism
where
    Source: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Source == Target,
    Focus == Replacement
{
    public func appending<
        NextFocus: ~Copyable & Escapable,
        ForwardFailure: Swift::Error,
        BackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Focus, NextFocus, NextFocus>
            .Isomorphism.Partial<ForwardFailure, BackwardFailure>
    )
        -> Optic<Source, Source, NextFocus, NextFocus>
        .Isomorphism.Partial<ForwardFailure, BackwardFailure>
    {
        partial.appending(next)
    }
}
