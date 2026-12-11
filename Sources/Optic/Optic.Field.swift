extension Optic
where
    Source == Target,
    Source: Copyable & Escapable,
    Focus == Replacement,
    Focus: Copyable & Escapable
{
    public struct Field {
        public let identity: __OpticFieldIdentity
        public let get: (Source) -> Focus
        public let modify: (inout Source, (inout Focus) -> Swift::Void) -> Swift::Void

        public init(
            identity: __OpticFieldIdentity,
            get: @escaping (Source) -> Focus,
            modify: @escaping (inout Source, (inout Focus) -> Swift::Void) -> Swift::Void
        ) {
            self.identity = identity
            self.get = get
            self.modify = modify
        }
    }
}

extension Optic.Field {
    public typealias Identity = __OpticFieldIdentity

    public func set(_ source: inout Source, to replacement: Focus) {
        modify(&source) { $0 = replacement }
    }

    public var lens: Optic<Source, Source, Focus, Focus>.Lens {
        .init(
            get: get,
            set: { [modify] source, replacement in
                var whole = source
                modify(&whole) { $0 = replacement }
                return whole
            }
        )
    }

    public func appending<Part: Copyable & Escapable>(
        _ next: Optic<Focus, Focus, Part, Part>.Field
    ) -> Optic<Source, Source, Part, Part>.Field {
        .init(
            identity: identity.appending(next.identity),
            get: { [get] source in next.get(get(source)) },
            modify: { [modify] source, transform in
                modify(&source) { focus in next.modify(&focus, transform) }
            }
        )
    }
}
