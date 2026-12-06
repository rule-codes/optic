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

    /// The raw value of `represented`: the embedding of the `rawValue` prism.
    fileprivate static func raw(_ represented: Self) -> RawValue {
        represented.rawValue
    }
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
            embed: Represented.raw
        )
    }
}
