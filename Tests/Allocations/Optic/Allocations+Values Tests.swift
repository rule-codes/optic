#if (os(macOS) || os(Linux)) && !DEBUG
    import Optic

    extension Allocations {
        typealias Numbers = Optic<Int, Int, Int, Int>

        static var isomorphism: Numbers.Isomorphism { Numbers.Isomorphism(forward: { $0 }, backward: { $0 }) }

        static var lens: Numbers.Lens { Numbers.Lens(isomorphism) }

        static var prism: Numbers.Prism { Numbers.Prism(isomorphism) }

        static var affine: Numbers.Affine { Numbers.Affine(isomorphism) }

        static var setter: Numbers.Setter { Numbers.Setter(isomorphism) }

        static var traversal: Numbers.Traversal { Numbers.Traversal(isomorphism) }

        static var fold: Numbers.Fold { Numbers.Fold(lens) }

        static var total: Numbers.Adapter<Never, Never> { isomorphism.adapter }

        static var forward: Numbers.Adapter<CancellationError, Never> { .init(forward: { value throws(CancellationError) in value }, backward: { $0 }) }

        static var backward: Numbers.Adapter<Never, CancellationError> { .init(forward: { $0 }, backward: { value throws(CancellationError) in value }) }

        static var failing: Numbers.Adapter<CancellationError, CancellationError> {
            .init(forward: { value throws(CancellationError) in value }, backward: { value throws(CancellationError) in value })
        }

        static var partial: Numbers.Isomorphism.Partial<CancellationError, CancellationError> {
            .init(forward: { value throws(CancellationError) in value }, backward: { value throws(CancellationError) in value })
        }

        static var identity: __OpticFieldIdentity { __OpticFieldIdentity(positions: [0]) }

        static var field: Numbers.Field { Numbers.Field(identity: identity, get: { $0 }, modify: { $1(&$0) }) }
    }
#endif
