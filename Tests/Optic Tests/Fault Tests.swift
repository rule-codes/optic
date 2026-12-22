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

@Test(.timeLimit(.minutes(1)))
func `a fixed prism refuses a value that is unequal to itself`() async {
    await #expect(processExitsWith: .failure) {
        _ = Optic<Double, Double, Void, Void>.Prism.fixed(.nan)
    }
}
