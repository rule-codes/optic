import Either

/// The prisms of a `RawRepresentable` type, reached as `Represented.prisms`: `rawValue` matches every raw value that
/// has a value of `Represented`.
public struct __OpticRawValuePrisms<Represented: Swift::RawRepresentable>: Swift::Sendable {
    public init() {}
}

extension Swift::RawRepresentable
where
    Self: Copyable & Escapable,
    RawValue: Copyable & Escapable
{
    public static var prisms: __OpticRawValuePrisms<Self> { .init() }
}

extension __OpticRawValuePrisms
where
    Represented: Copyable & Escapable,
    Represented.RawValue: Copyable & Escapable
{
    public var rawValue:
        Optic<
            Represented.RawValue,
            Represented.RawValue,
            Represented,
            Represented
        >.Prism
    {
        .init(
            match: { rawValue in
                guard let represented = Represented(rawValue: rawValue) else {
                    return .left(rawValue)
                }
                return .right(represented)
            },
            embed: { $0.rawValue }
        )
    }
}

@available(*, deprecated, renamed: "__OpticRawValuePrisms")
public typealias Prisms<Represented: Swift::RawRepresentable> = __OpticRawValuePrisms<Represented>
