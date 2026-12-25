extension Optic.Prism
where
    Source: ~Copyable & Escapable,
    Target == Source,
    Focus: ~Copyable & Escapable,
    Replacement == Focus
{
    public struct Sendable: Swift::Sendable {
        public let embed: @Sendable (consuming Focus) -> Source
        public let extract: @Sendable (consuming Source) -> Focus?

        public init(
            embed: @escaping @Sendable (consuming Focus) -> Source,
            extract: @escaping @Sendable (consuming Source) -> Focus?
        ) {
            self.embed = embed
            self.extract = extract
        }
    }
}

extension Optic.Prism.Sendable
where
    Source: ~Copyable & Escapable,
    Target == Source,
    Focus: ~Copyable & Escapable,
    Replacement == Focus
{
    @inlinable
    public func appending<Next: ~Copyable & Escapable>(
        _ next: Optic<Focus, Focus, Next, Next>.Prism.Sendable
    ) -> Optic<Source, Source, Next, Next>.Prism.Sendable {
        let embed = self.embed
        let extract = self.extract
        return .init(
            embed: { embed(next.embed($0)) },
            extract: { source in
                switch extract(source) {
                case .none: nil
                case .some(let focus): next.extract(focus)
                }
            }
        )
    }
}

extension Optic.Prism.Sendable
where
    Source: ~Copyable & Escapable,
    Target == Source,
    Focus == Source,
    Replacement == Source
{
    @inlinable
    public static var identity: Self {
        .init(embed: { $0 }, extract: { $0 })
    }
}

extension Optic.Prism
where
    Source: Copyable & Escapable,
    Target == Source,
    Focus: Copyable & Escapable,
    Replacement == Focus
{
    public init(_ sendable: Sendable) {
        let extract = sendable.extract
        self.init(
            match: { source in
                guard let focus = extract(source) else { return .left(source) }
                return .right(focus)
            },
            embed: sendable.embed
        )
    }
}
