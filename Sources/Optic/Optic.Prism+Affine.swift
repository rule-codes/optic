extension Optic.Prism
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{
    /// The same match and embed as an `Optic.Affine`, whose reconstruction ignores the source.
    public var affine: Optic<Source, Target, Focus, Replacement>.Affine {
        .init { source in
            switch self.match(source) {
            case .left(let target): return .left(target)
            case .right(let focus): return .right((focus: focus, reconstruct: self.embed))
            }
        }
    }

    @available(*, deprecated, message: "rewrite: affine")
    public func asAffine() -> Optic<Source, Target, Focus, Replacement>.Affine {
        affine
    }
}
