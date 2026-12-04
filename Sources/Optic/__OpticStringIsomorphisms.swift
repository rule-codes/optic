/// The isomorphisms of `String`, reached as `String.isomorphisms`.
public struct __OpticStringIsomorphisms: Swift::Sendable {
    public init() {}
}

extension __OpticStringIsomorphisms {
    public var substring:
        Optic<
            Substring,
            Substring,
            String,
            String
        >.Isomorphism
    {
        .init(
            forward: { String($0) },
            backward: { Substring($0) }
        )
    }
}

extension Swift::String {
    @available(*, deprecated, renamed: "__OpticStringIsomorphisms")
    public typealias Isomorphisms = __OpticStringIsomorphisms
}
