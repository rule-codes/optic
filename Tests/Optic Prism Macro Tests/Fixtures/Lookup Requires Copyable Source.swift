import AccessibilityFixture

func extract(_ node: consuming Linear.Node) -> Token? {
    node[dynamicMember: \.leaf]
}
