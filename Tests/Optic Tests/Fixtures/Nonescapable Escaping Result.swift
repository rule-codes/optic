import ArrowFixture
import Either

enum Scoped {
    struct Source: ~Escapable {
        let value: Int
    }

    struct Target: ~Escapable {
        let value: Int
    }

    struct Focus: ~Escapable {
        let value: Int
    }

    struct Replacement: ~Escapable {
        let value: Int
    }
}

enum Probe {
    enum Target: ~Escapable {
        case value(Int)
        case other(Scoped.Source)
    }

    enum Focus: ~Escapable {
        case value(Scoped.Focus)
        case other(Scoped.Source)
    }
}

func proveStoredMatchRequiresEscapableTarget() {
    _ = Family<Probe.Target, Scoped.Target, Int, Scoped.Replacement>.Relaxed.Whole(
        match: { source in
            switch source {
            case .value(let value): .right(value)
            case .other(let source): .left(Scoped.Target(value: source.value))
            }
        },
        embed: { replacement in
            Scoped.Target(value: replacement.value)
        }
    )
}

func proveStoredMatchRequiresEscapableFocus() {
    _ = Family<Probe.Focus, Int, Scoped.Focus, Int>.Relaxed.Part(
        match: { source in
            switch source {
            case .value(let focus): .right(focus)
            case .other(let source): .left(source.value)
            }
        },
        embed: { replacement in
            replacement
        }
    )
}
