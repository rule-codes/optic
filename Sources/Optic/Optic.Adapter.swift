public import Either

extension Optic
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & ~Escapable
{

    public struct Adapter<
        ForwardFailure: Swift::Error,
        BackwardFailure: Swift::Error
    > {
        public var forward: (consuming Source) throws(ForwardFailure) -> Focus
        public var backward: (consuming Replacement) throws(BackwardFailure) -> Target

        public init(
            forward: @escaping (consuming Source) throws(ForwardFailure) -> Focus,
            backward: @escaping (consuming Replacement) throws(BackwardFailure) -> Target
        ) {
            self.forward = forward
            self.backward = backward
        }
    }
}

private func composeFailures<
    Input: ~Copyable & ~Escapable,
    Intermediate: ~Copyable & Escapable,
    Output: ~Copyable & Escapable,
    FirstFailure: Swift::Error,
    SecondFailure: Swift::Error
>(
    _ first: @escaping (consuming Input) throws(FirstFailure) -> Intermediate,
    then second: @escaping (consuming Intermediate) throws(SecondFailure) -> Output
) -> (consuming Input) throws(Either<FirstFailure, SecondFailure>) -> Output {
    { input in
        let intermediate: Intermediate
        do throws(FirstFailure) {
            intermediate = try first(input)
        } catch {
            throw .left(error)
        }
        do throws(SecondFailure) {
            return try second(intermediate)
        } catch {
            throw .right(error)
        }
    }
}

private func composeBackwardFailures<
    Input: ~Copyable & ~Escapable,
    Intermediate: ~Copyable & Escapable,
    Output: ~Copyable & Escapable,
    FirstFailure: Swift::Error,
    SecondFailure: Swift::Error
>(
    _ first: @escaping (consuming Intermediate) throws(FirstFailure) -> Output,
    after second: @escaping (consuming Input) throws(SecondFailure) -> Intermediate
) -> (consuming Input) throws(Either<FirstFailure, SecondFailure>) -> Output {
    { input in
        let intermediate: Intermediate
        do throws(SecondFailure) {
            intermediate = try second(input)
        } catch {
            throw .right(error)
        }
        do throws(FirstFailure) {
            return try first(intermediate)
        } catch {
            throw .left(error)
        }
    }
}

extension Optic.Adapter
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & Escapable
{

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<Never, Never>
    where ForwardFailure == Never, BackwardFailure == Never {
        .init(
            forward: { next.forward(forward($0)) },
            backward: { backward(next.backward($0)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<Never, NextBackwardFailure>
    where ForwardFailure == Never, BackwardFailure == Never {
        .init(
            forward: { next.forward(forward($0)) },
            backward: { input throws(NextBackwardFailure) in backward(try next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<Never, BackwardFailure>
    where ForwardFailure == Never {
        .init(
            forward: { next.forward(forward($0)) },
            backward: { input throws(BackwardFailure) in try backward(next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<Never, Either<BackwardFailure, NextBackwardFailure>>
    where ForwardFailure == Never {
        .init(
            forward: { next.forward(forward($0)) },
            backward: composeBackwardFailures(backward, after: next.backward)
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<NextForwardFailure, Never>
    where ForwardFailure == Never, BackwardFailure == Never {
        .init(
            forward: { input throws(NextForwardFailure) in try next.forward(forward(input)) },
            backward: { backward(next.backward($0)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<NextForwardFailure, NextBackwardFailure>
    where ForwardFailure == Never, BackwardFailure == Never {
        .init(
            forward: { input throws(NextForwardFailure) in try next.forward(forward(input)) },
            backward: { input throws(NextBackwardFailure) in backward(try next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<NextForwardFailure, BackwardFailure>
    where ForwardFailure == Never {
        .init(
            forward: { input throws(NextForwardFailure) in try next.forward(forward(input)) },
            backward: { input throws(BackwardFailure) in try backward(next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<
            NextForwardFailure,
            Either<BackwardFailure, NextBackwardFailure>
        >
    where ForwardFailure == Never {
        .init(
            forward: { input throws(NextForwardFailure) in try next.forward(forward(input)) },
            backward: composeBackwardFailures(backward, after: next.backward)
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<ForwardFailure, Never>
    where BackwardFailure == Never {
        .init(
            forward: { input throws(ForwardFailure) in next.forward(try forward(input)) },
            backward: { backward(next.backward($0)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<ForwardFailure, NextBackwardFailure>
    where BackwardFailure == Never {
        .init(
            forward: { input throws(ForwardFailure) in next.forward(try forward(input)) },
            backward: { input throws(NextBackwardFailure) in backward(try next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<ForwardFailure, BackwardFailure>
    {
        .init(
            forward: { input throws(ForwardFailure) in next.forward(try forward(input)) },
            backward: { input throws(BackwardFailure) in try backward(next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<Never, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<
            ForwardFailure,
            Either<BackwardFailure, NextBackwardFailure>
        >
    {
        .init(
            forward: { input throws(ForwardFailure) in next.forward(try forward(input)) },
            backward: composeBackwardFailures(backward, after: next.backward)
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<Either<ForwardFailure, NextForwardFailure>, Never>
    where BackwardFailure == Never {
        .init(
            forward: composeFailures(forward, then: next.forward),
            backward: { backward(next.backward($0)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<
            Either<ForwardFailure, NextForwardFailure>,
            NextBackwardFailure
        >
    where BackwardFailure == Never {
        .init(
            forward: composeFailures(forward, then: next.forward),
            backward: { input throws(NextBackwardFailure) in backward(try next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, Never>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<
            Either<ForwardFailure, NextForwardFailure>,
            BackwardFailure
        >
    {
        .init(
            forward: composeFailures(forward, then: next.forward),
            backward: { input throws(BackwardFailure) in try backward(next.backward(input)) }
        )
    }

    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable,
        NextForwardFailure: Swift::Error,
        NextBackwardFailure: Swift::Error
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Adapter<NextForwardFailure, NextBackwardFailure>
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<
            Either<ForwardFailure, NextForwardFailure>,
            Either<BackwardFailure, NextBackwardFailure>
        >
    {
        .init(
            forward: composeFailures(forward, then: next.forward),
            backward: composeBackwardFailures(backward, after: next.backward)
        )
    }
}

extension Optic.Adapter
where
    Source: ~Copyable & ~Escapable,
    Target: ~Copyable & Escapable,
    Focus: ~Copyable & Escapable,
    Replacement: ~Copyable & Escapable
{
    public func appending<
        NextFocus: ~Copyable & Escapable,
        NextReplacement: ~Copyable & ~Escapable
    >(
        _ next: Optic<Focus, Replacement, NextFocus, NextReplacement>
            .Isomorphism
    )
        -> Optic<Source, Target, NextFocus, NextReplacement>
        .Adapter<ForwardFailure, BackwardFailure>
    {
        appending(next.adapter)
    }
}
