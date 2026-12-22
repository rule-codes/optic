import Either

public struct __OpticRawValuePrisms<Represented: Swift::RawRepresentable>: Swift::Sendable {
    public init() {}
}

extension Swift::RawRepresentable
where
    Self: Copyable & Escapable,
    RawValue: Copyable & Escapable
{
    public static var prisms: __OpticRawValuePrisms<Self> { .init() }

    fileprivate static func raw(_ represented: Self) -> RawValue {
        represented.rawValue
    }
}

extension __OpticRawValuePrisms
where
    Represented: Copyable & Escapable,
    Represented.RawValue: Copyable & Escapable & Equatable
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
                guard let represented = Represented(rawValue: rawValue), Represented.raw(represented) == rawValue else {
                    return .left(rawValue)
                }
                return .right(represented)
            },
            embed: Represented.raw
        )
    }
}
