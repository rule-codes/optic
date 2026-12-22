#if Macro
    public import Optic_Case_Macro
    import Testing

    @MainActor
    @Cases
    @Prisms
    @Folds
    private enum Isolated {
        case a(Int)
        case b
    }

    @Test @MainActor
    func `an isolated enum derives cases`() {
        #expect(Isolated.cases.a.prism.extract(.a(1)) == 1)
    }
#endif
