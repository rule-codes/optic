#if Macro
    import Optic_Case_Macro
    import Testing

    @Prisms
    @Folds
    @Cases
    private enum Choice {
        case none
        case name(String)
        case pair(Int, String)
    }

    private struct LinearToken: ~Copyable {
        let value: Int
    }

    @Prisms
    @Folds
    @Cases
    private enum Linear: ~Copyable {
        case token(LinearToken)
        case empty
    }

    @Test
    func `a derived case pairs its prism with its fold`() {
        #expect(Choice.cases.name.matches(.name("Blob")))
        #expect(!Choice.cases.name.matches(.none))
        #expect(Choice.cases.none.matches(.none))

        var seen: String? = nil
        let visited = Choice.cases.name.visit(.name("Blob")) { seen = $0 }
        #expect(visited)
        #expect(seen == "Blob")

        switch Choice.cases.pair.match(.pair(1, "one")) {
        case .right(let pair):
            #expect(pair.0 == 1)
            #expect(pair.1 == "one")

        case .left:
            Issue.record("Expected the pair case to match")
        }
        #expect(Choice.cases.name.matches(Choice.cases.name.embed("Blob")))
    }

    @Test
    func `a derived case lends a noncopyable payload and embeds one`() {
        var seen = 0
        let visited = Linear.cases.token.visit(.token(.init(value: 3))) { seen = $0.value }
        #expect(visited)
        #expect(seen == 3)
        let empty = Linear.cases.empty.matches(.empty)
        #expect(empty)
        let embedded = Linear.cases.token.embed(.init(value: 4))
        let matched = Linear.cases.token.matches(embedded)
        #expect(matched)
    }

    @Prisms
    @Folds
    @Cases
    private enum Conditional: Equatable {
        case always(Int)
        #if canImport(Swift)
            case present(String)
            #if !canImport(Swift)
                case nestedAbsent(UndeclaredInNestedBlock)
            #endif
        #else
            case absent(UndeclaredInElseBlock)
        #endif
    }

    @Test
    func `cases inside conditional compilation blocks have prisms folds and cases`() {
        #expect(Conditional.prisms.present.extract(.present("a")) == "a")
        #expect(Conditional.prisms.present.extract(.always(1)) == nil)
        #expect(Conditional.prisms.always.extract(.present("a")) == nil)
        #expect(Conditional.prisms.present.embed("b") == .present("b"))
        #expect(Conditional.folds.present.extract(.present("c")) == "c")
        #expect(!Conditional.folds.always.matches(.present("c")))
        #expect(Conditional.cases.present.matches(.present("d")))
    }

    @Prisms
    @Folds
    @Cases
    private enum Shaped {
        case empty
        case labeled(code: Int, note: String)
    }

    @Test
    func `a case without a payload focuses Void and a payload of several values keeps its labels`() {
        let empty: Optic<Shaped, Shaped, Void, Void>.Case = Shaped.cases.empty
        let labeled: Optic<Shaped, Shaped, (code: Int, note: String), (code: Int, note: String)>.Case = Shaped.cases.labeled

        #expect(empty.matches(empty.embed(())))
        switch labeled.match(.labeled(code: 7, note: "seven")) {
        case .right(let payload):
            #expect(payload.code == 7)
            #expect(payload.note == "seven")

        case .left:
            Issue.record("Expected the labeled case to match")
        }
    }
#endif
