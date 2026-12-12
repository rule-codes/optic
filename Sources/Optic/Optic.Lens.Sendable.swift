extension Optic.Lens
where
    Source: Copyable & Escapable,
    Target: Copyable & Escapable,
    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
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

extension Optic.Lens.Sendable
where
    Source: Copyable & Escapable,
    Target: Copyable & Escapable,
    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    public func appending<NextFocus, NextReplacement>(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>.Lens.Sendable
    ) -> Optic<Source, Target, NextFocus, NextReplacement>.Lens.Sendable {
        let get = self.get
        let set = self.set
        return .init(
            get: { next.get(get($0)) },
            set: { source, replacement in set(source, next.set(get(source), replacement)) }
        )
    }
}

extension Optic.Lens.Sendable
where
    Source: Copyable & Escapable,
    Target == Source,
    Focus == Source,
    Replacement == Source
{
    public static var identity: Self {
        .init(get: { $0 }, set: { _, replacement in replacement })
    }
}

extension Optic.Lens.Sendable
where
    Source: Copyable & Escapable,
    Target == Source,
    Focus: Copyable & Escapable,
    Replacement == Focus
{
    public init(_ keyPath: any WritableKeyPath<Source, Focus> & Swift::Sendable) {
        self.init(
            get: { $0[keyPath: keyPath] },
            set: { source, replacement in
                var source = source
                source[keyPath: keyPath] = replacement
                return source
            }
        )
    }
}
