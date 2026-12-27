extension Optic.Traversal
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,

    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    public struct Bazaar {
        public private(set) var focuses: [Focus]
        private let mapping: ([Focus], (consuming Focus) -> Replacement) -> Target

        public init(
            focuses: consuming [Focus],
            map: @escaping ([Focus], (consuming Focus) -> Replacement) -> Target
        ) {
            self.focuses = focuses
            self.mapping = map
        }
    }
}

extension Optic.Traversal.Bazaar
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: Copyable & Escapable,
    Replacement: Copyable & Escapable
{
    public consuming func map(
        _ transform: (consuming Focus) -> Replacement
    ) -> Target {
        mapping(focuses, transform)
    }
}
