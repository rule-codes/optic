#if Macro
    import SwiftSyntax

    enum Access: Int, Comparable {
        case `private`
        case `fileprivate`
        case `internal`
        case package
        case `public`
    }

    extension Access {
        static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

        init?(_ name: String) {
            switch name {
            case "private": self = .private
            case "fileprivate": self = .fileprivate
            case "internal": self = .internal
            case "package": self = .package
            case "public", "open": self = .public
            default: return nil
            }
        }

        init(type modifiers: DeclModifierListSyntax) {
            let written = modifiers.filter { $0.detail == nil }.compactMap { Access($0.name.text) }.first
            self = written.map { max($0, .internal) } ?? .internal
        }

        init(setterOf modifiers: DeclModifierListSyntax) {
            let setter = modifiers.first { $0.detail != nil && Access($0.name.text) != nil }
            let written = setter ?? modifiers.first { Access($0.name.text) != nil }
            self = written.flatMap { Access($0.name.text) } ?? .internal
        }

        func prefix(within type: Access) -> String {
            switch min(self, type) {
            case .private, .fileprivate: "fileprivate "
            case .internal: ""
            case .package: "package "
            case .public: "public "
            }
        }

        var prefix: String { prefix(within: self) }
    }
#endif
