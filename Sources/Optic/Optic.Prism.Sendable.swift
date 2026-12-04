extension Optic.Prism
where
    Source: Copyable & Escapable,
    Target == Source,
    Focus: Copyable & Escapable,
    Replacement == Focus
{
    /// A prism whose `embed` and `extract` are `@Sendable`, so that it can cross isolation boundaries.
    public struct Sendable: Swift::Sendable {
        public let embed: @Sendable (Focus) -> Source
        public let extract: @Sendable (Source) -> Focus?

        public init(
            embed: @escaping @Sendable (Focus) -> Source,
            extract: @escaping @Sendable (Source) -> Focus?
        ) {
            self.embed = embed
            self.extract = extract
        }
    }
}

extension Optic
where
    Source: Copyable & Escapable,
    Target == Source,
    Focus: Copyable & Escapable,
    Replacement == Focus
{
    @available(*, deprecated, message: "rewrite: Prism.Sendable")
    public typealias SendablePrism = Prism.Sendable
}
