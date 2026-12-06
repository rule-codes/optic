import Either

public enum Family<
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & ~Escapable,
    Focus: ~Copyable & ~Escapable,
    Replacement: ~Copyable & ~Escapable
> {
    public enum Relaxed {}
}

extension Family.Relaxed where Focus: Escapable {
    public struct Whole {
        public let match: (consuming Source) -> Either<Target, Focus>
        public let embed: (consuming Replacement) -> Target

        public init(
            match: @escaping (consuming Source) -> Either<Target, Focus>,
            embed: @escaping (consuming Replacement) -> Target
        ) {
            self.match = match
            self.embed = embed
        }
    }
}

extension Family.Relaxed where Target: Escapable {
    public struct Part {
        public let match: (consuming Source) -> Either<Target, Focus>
        public let embed: (consuming Replacement) -> Target

        public init(
            match: @escaping (consuming Source) -> Either<Target, Focus>,
            embed: @escaping (consuming Replacement) -> Target
        ) {
            self.match = match
            self.embed = embed
        }
    }
}
