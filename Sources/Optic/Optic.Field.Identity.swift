public struct __OpticFieldIdentity: Swift::Hashable, Swift::Sendable {
    public let positions: [Swift::Int]

    public init(positions: [Swift::Int]) {
        self.positions = positions
    }
}

extension __OpticFieldIdentity {
    public func appending(_ other: Self) -> Self {
        .init(positions: positions + other.positions)
    }
}
