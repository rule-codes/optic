extension Optic.Lens
where
    Source: Copyable & Escapable,
    Target: Copyable & Escapable,
    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    /// A lens whose `get` and `set` are `@Sendable`, so that it can cross isolation boundaries.
    public struct Sendable: Swift::Sendable {
        public let get: @Sendable (Source) -> Focus
        public let set: @Sendable (Source, Replacement) -> Target

        public init(
            get: @escaping @Sendable (Source) -> Focus,
            set: @escaping @Sendable (Source, Replacement) -> Target
        ) {
            self.get = get
            self.set = set
        }
    }
}

extension Optic
where
    Source: Copyable & Escapable,
    Target: Copyable & Escapable,
    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    @available(*, deprecated, message: "rewrite: Lens.Sendable")
    public typealias SendableLens = Lens.Sendable
}
