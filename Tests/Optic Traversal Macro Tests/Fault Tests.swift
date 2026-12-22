#if Macro
    public import Optic_Traversal_Macro
    import Testing

    @Lenses
    @Traversals
    private struct Generic {
        var values: [Int]
    }

    @Optic_Lens_Macro.Lenses
    @Traversals
    private struct Qualified {
        var values: [Int]
    }

    @Lenses
    @Traversals
    private struct Recursive {
        var kids: [Self]
    }

    @MainActor
    @Lenses
    @Traversals
    private struct Isolated {
        var values: [Int]
    }

    @Test
    func `generic, qualified and recursive arrays have traversals`() {
        #expect(Generic.traversals.values.get(Generic(values: [1])) == [1])
        #expect(Qualified.traversals.values.get(Qualified(values: [2])) == [2])
        #expect(Recursive.traversals.kids.get(Recursive(kids: [])).isEmpty)
    }
#endif
