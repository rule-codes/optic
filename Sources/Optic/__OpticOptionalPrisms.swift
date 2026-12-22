import Either

public struct __OpticOptionalPrisms<Wrapped: Copyable & Escapable>: Swift::Sendable {
    public init() {}
}

extension __OpticOptionalPrisms {
    public var none: Optic<Wrapped?, Wrapped?, Void, Void>.Prism {
        .init(
            match: { source in
                switch source {
                case .none: return .right(())
                case .some(let wrapped): return .left(.some(wrapped))
                }
            },
            embed: { _ in .none }
        )
    }

    public var some: Optic<Wrapped?, Wrapped?, Wrapped, Wrapped>.Prism {
        .init(
            match: { source in
                switch source {
                case .none: return .left(.none)
                case .some(let wrapped): return .right(wrapped)
                }
            },
            embed: Swift::Optional.some
        )
    }
}
