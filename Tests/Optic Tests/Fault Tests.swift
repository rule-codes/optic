import Either
import Optic
import Testing

private struct Lowercased: RawRepresentable, Equatable {
    let rawValue: String

    init?(rawValue: String) {
        self.rawValue = rawValue.lowercased()
    }
}

@Test
func `a raw value that the initializer changes does not match`() {
    let prism = Lowercased.prisms.rawValue

    #expect(prism.matches("a"))
    #expect(!prism.matches("A"))
}

@Test
func `a value that is unequal to itself has no fixed prism`() {
    #expect(Optic<Double, Double, Void, Void>.Prism.fixed(.nan) == nil)
    #expect(Optic<Double, Double, Void, Void>.Prism.fixed(.infinity)?.matches(.infinity) == true)
}
