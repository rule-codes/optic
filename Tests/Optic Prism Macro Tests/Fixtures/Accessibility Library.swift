public import Optic_Prism_Macro

@Prisms
@dynamicMemberLookup
public enum Node<Value> {
    case leaf(Value)
    case empty
}

public enum Plain {
    @Prisms
    public enum Node {
        case leaf(Int)
        case empty
    }
}

public struct Token: ~Copyable {
    public init() {}
}

public enum Linear {
    @Prisms
    public enum Node: ~Copyable {
        case leaf(Token)
        case empty
    }
}
