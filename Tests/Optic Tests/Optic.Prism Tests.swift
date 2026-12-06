import Testing

@testable import Optic

@MainActor
extension `Prism Tests`.Unit {

    enum Outcome<T: Sendable>: Equatable, Sendable where T: Equatable {
        case success(T)
        case failure(String)
    }

    static let successPrism = Optic<Outcome<Int>, Outcome<Int>, Int, Int>.Prism(
        embed: { .success($0) },
        extract: {
            guard case .success(let v) = $0 else { return nil }
            return v
        }
    )

    static let failurePrism = Optic<Outcome<Int>, Outcome<Int>, String, String>.Prism(
        embed: { .failure($0) },
        extract: {
            guard case .failure(let e) = $0 else { return nil }
            return e
        }
    )

    @Test
    func `embed constructs Whole from Part`() {
        #expect(Self.successPrism.embed(42) == .success(42))
        #expect(Self.failurePrism.embed("error") == .failure("error"))
    }

    @Test
    func `extract optionally extracts Part from Whole`() {
        #expect(Self.successPrism.extract(.success(42)) == 42)
        #expect(Self.successPrism.extract(.failure("error")) == nil)
        #expect(Self.failurePrism.extract(.failure("error")) == "error")
        #expect(Self.failurePrism.extract(.success(42)) == nil)
    }

    @Test
    func `Extracting an embedded prism payload restores the payload`() {
        let part = 42
        #expect(Self.successPrism.extract(Self.successPrism.embed(part)) == part)
    }

    @Test
    func `Embedding a successfully extracted prism payload restores the whole`() {
        let whole: Outcome<Int> = .success(42)
        if let extracted = Self.successPrism.extract(whole) {
            #expect(Self.successPrism.embed(extracted) == whole)
        }
    }

    @Test
    func `composing chains two prisms`() {
        let outerPrism = Optic<Outcome<Outcome<Int>>, Outcome<Outcome<Int>>, Outcome<Int>, Outcome<Int>>.Prism(
            embed: { .success($0) },
            extract: {
                guard case .success(let v) = $0 else { return nil }
                return v
            }
        )

        let composed = Optic.Prism.composing(outerPrism, Self.successPrism)

        let nested: Outcome<Outcome<Int>> = .success(.success(42))
        #expect(composed.extract(nested) == 42)
        #expect(composed.embed(42) == .success(.success(42)))
    }

    @Test
    func `appending chains prisms`() {
        let outerPrism = Optic<Outcome<Outcome<Int>>, Outcome<Outcome<Int>>, Outcome<Int>, Outcome<Int>>.Prism(
            embed: { .success($0) },
            extract: {
                guard case .success(let v) = $0 else { return nil }
                return v
            }
        )

        let composed = outerPrism.appending(Self.successPrism)

        let nested: Outcome<Outcome<Int>> = .success(.success(42))
        #expect(composed.extract(nested) == 42)
        #expect(composed.embed(42) == .success(.success(42)))
    }

    @Test
    func `identity passes values through unchanged`() {
        let id: Optic<Int, Int, Int, Int>.Prism = .identity

        #expect(id.embed(42) == 42)
        #expect(id.extract(42) == 42)
    }

    @Test
    func `matches returns true when extraction succeeds`() {
        #expect(Self.successPrism.matches(.success(42)) == true)
        #expect(Self.successPrism.matches(.failure("error")) == false)
    }

    @Test
    func `modify transforms the part if present`() {
        let whole: Outcome<Int> = .success(42)
        let result = Self.successPrism.modify(whole) { $0 * 2 }
        #expect(result == .success(84))
    }

    @Test
    func `modify returns whole unchanged when extraction fails`() {
        let whole: Outcome<Int> = .failure("error")
        let result = Self.successPrism.modify(whole) { $0 * 2 }
        #expect(result == .failure("error"))
    }

    @Test
    func `A prism updates its matching payload in place`() {
        var whole: Outcome<Int> = .success(42)
        Self.successPrism.modify(&whole) { $0 *= 2 }
        #expect(whole == .success(84))
    }

    @Test
    func `Prism construction preserves the source isomorphism focus behavior`() {
        let iso = Optic<Int, Int, String, String>.Isomorphism(
            forward: { String($0) },
            backward: { Int($0)! }
        )

        let prism = Optic.Prism(iso)

        #expect(prism.embed("42") == 42)
        #expect(prism.extract(42) == "42")
    }

    @Test
    func `A matching prism selects its switch case`() {
        let value: Outcome<Int> = .success(42)

        switch value {
        case Self.successPrism:

            break

        default:
            Issue.record("Expected success case to match")
        }
    }
}

enum Variant: Hashable, Sendable {
    case intCase(Int)
    case stringCase(String)
    case voidCase
}

extension Variant {
    static var intCasePrism: Optic<Variant, Variant, Int, Int>.Prism {
        Optic.Prism(
            embed: { .intCase($0) },
            extract: {
                guard case .intCase(let v) = $0 else { return nil }
                return v
            }
        )
    }

    static var stringCasePrism: Optic<Variant, Variant, String, String>.Prism {
        Optic.Prism(
            embed: { .stringCase($0) },
            extract: {
                guard case .stringCase(let v) = $0 else { return nil }
                return v
            }
        )
    }

    static var voidCasePrism: Optic<Variant, Variant, Void, Void>.Prism {
        Optic.Prism(
            embed: { .voidCase },
            extract: {
                guard case .voidCase = $0 else { return nil }
                return ()
            }
        )
    }
}

extension `Prism Tests`.Unit {
    @Test
    func `embed creates correct value`() {
        let prism = Variant.intCasePrism
        let result = prism.embed(42)
        #expect(result == .intCase(42))
    }

    @Test
    func `extract returns value for matching case`() {
        let prism = Variant.intCasePrism
        let result = prism.extract(.intCase(42))
        #expect(result == 42)
    }

    @Test
    func `extract returns nil for non-matching case`() {
        let prism = Variant.intCasePrism
        let result = prism.extract(.stringCase("hello"))
        #expect(result == nil)
    }

    @Test
    func `roundtrip preserves value`() {
        let prism = Variant.intCasePrism
        let original = 42
        let embedded = prism.embed(original)
        let extracted = prism.extract(embedded)
        #expect(extracted == original)
    }
}

extension `Prism Tests`.Unit {
    @Test
    func `matches returns true for matching case`() {
        let prism = Variant.intCasePrism
        #expect(prism.matches(.intCase(42)))
    }

    @Test
    func `matches returns false for non-matching case`() {
        let prism = Variant.intCasePrism
        #expect(!prism.matches(.stringCase("hello")))
    }

    @Test
    func `modify transforms matching case`() {
        let prism = Variant.intCasePrism
        let result = prism.modify(.intCase(10)) { $0 * 2 }
        #expect(result == .intCase(20))
    }

    @Test
    func `modify returns original for non-matching case`() {
        let prism = Variant.intCasePrism
        let original = Variant.stringCase("hello")
        let result = prism.modify(original) { $0 * 2 }
        #expect(result == original)
    }

    @Test
    func `modify inout transforms matching case in place`() {
        let prism = Variant.intCasePrism
        var value = Variant.intCase(10)
        prism.modify(&value) { $0 *= 2 }
        #expect(value == .intCase(20))
    }

    @Test
    func `modify inout does nothing for non-matching case`() {
        let prism = Variant.intCasePrism
        var value = Variant.stringCase("hello")
        let original = value
        prism.modify(&value) { $0 *= 2 }
        #expect(value == original)
    }

    @Test
    func `modify inout allows complex in-place mutation`() {
        let prism = Variant.stringCasePrism
        var value = Variant.stringCase("hello")
        prism.modify(&value) { str in
            str.append(" world")
        }
        #expect(value == .stringCase("hello world"))
    }
}

extension `Prism Tests`.`Edge Case` {
    @Test
    func `identity embed returns same value`() {
        let prism = Optic<Int, Int, Int, Int>.Prism.identity
        #expect(prism.embed(42) == 42)
    }

    @Test
    func `identity extract returns same value`() {
        let prism = Optic<Int, Int, Int, Int>.Prism.identity
        #expect(prism.extract(42) == 42)
    }
}

extension `Prism Tests`.Integration {
    @Test
    func `composing two prisms embeds correctly`() {

        let optionalPrism = Result<Int, Failure>?.prisms.some
        let resultPrism = Result<Int, Failure>.prisms.success

        let composed = Optic.Prism.composing(optionalPrism, resultPrism)
        let result = composed.embed(42)
        #expect(result == .some(.success(42)))
    }

    @Test
    func `composing two prisms extracts correctly`() {
        let optionalPrism = Result<Int, Failure>?.prisms.some
        let resultPrism = Result<Int, Failure>.prisms.success

        let composed = Optic.Prism.composing(optionalPrism, resultPrism)
        let result = composed.extract(.some(.success(42)))
        #expect(result == 42)
    }

    @Test
    func `composing two prisms returns nil when outer fails`() {
        let optionalPrism = Result<Int, Failure>?.prisms.some
        let resultPrism = Result<Int, Failure>.prisms.success

        let composed = Optic.Prism.composing(optionalPrism, resultPrism)
        let result = composed.extract(nil)
        #expect(result == nil)
    }

    @Test
    func `composing two prisms returns nil when inner fails`() {
        let optionalPrism = Result<Int, Failure>?.prisms.some
        let resultPrism = Result<Int, Failure>.prisms.success

        let composed = Optic.Prism.composing(optionalPrism, resultPrism)
        let result = composed.extract(.some(.failure(.test)))
        #expect(result == nil)
    }

    @Test
    func `appending is equivalent to composing`() {
        let optionalPrism = Result<Int, Failure>?.prisms.some
        let resultPrism = Result<Int, Failure>.prisms.success

        let composed = Optic.Prism.composing(optionalPrism, resultPrism)
        let appended = optionalPrism.appending(resultPrism)

        let testValue: Result<Int, Failure>? = .some(.success(42))
        #expect(composed.extract(testValue) == appended.extract(testValue))
        #expect(composed.embed(42) == appended.embed(42))
    }
}

extension `Prism Tests`.`Edge Case` {
    @Test
    func `somePrism embed creates optional`() {
        let prism = Int?.prisms.some
        let result = prism.embed(42)
        #expect(result == .some(42))
    }

    @Test
    func `somePrism extract returns value from some`() {
        let prism = Int?.prisms.some
        let result = prism.extract(.some(42))
        #expect(result == 42)
    }

    @Test
    func `somePrism extract returns nil from none`() {
        let prism = Int?.prisms.some
        let result = prism.extract(nil)
        #expect(result == nil)
    }
}

extension `Prism Tests`.Unit {
    @Test
    func `pattern matching with prism returns true for matching case`() {
        let prism = Variant.intCasePrism
        let value = Variant.intCase(42)

        #expect(prism ~= value)
    }

    @Test
    func `pattern matching with prism returns false for non-matching case`() {
        let prism = Variant.intCasePrism
        let value = Variant.stringCase("hello")

        #expect(!(prism ~= value))
    }

    @Test
    func `pattern matching works in switch statement`() {
        let prism = Variant.intCasePrism
        let value = Variant.intCase(42)

        var matched = false
        switch value {
        case prism:
            matched = true

        default:
            break
        }

        #expect(matched)
    }

    @Test
    func `pattern matching distinguishes between cases`() {
        let intPrism = Variant.intCasePrism
        let stringPrism = Variant.stringCasePrism
        let value = Variant.stringCase("hello")

        #expect(!(intPrism ~= value))
        #expect(stringPrism ~= value)
    }
}

enum Failure: Swift::Error, Hashable, Sendable {
    case test
    case other
}

extension `Prism Tests`.Unit {
    @Test
    func `successPrism embed creates success result`() {
        let prism = Result<Int, Failure>.prisms.success
        let result = prism.embed(42)
        #expect(result == .success(42))
    }

    @Test
    func `successPrism extract returns value from success`() {
        let prism = Result<Int, Failure>.prisms.success
        let result = prism.extract(.success(42))
        #expect(result == 42)
    }

    @Test
    func `successPrism extract returns nil from failure`() {
        let prism = Result<Int, Failure>.prisms.success
        let result = prism.extract(.failure(.test))
        #expect(result == nil)
    }

    @Test
    func `failurePrism embed creates failure result`() {
        let prism = Result<Int, Failure>.prisms.failure
        let result = prism.embed(.test)
        #expect(result == .failure(.test))
    }

    @Test
    func `failurePrism extract returns error from failure`() {
        let prism = Result<Int, Failure>.prisms.failure
        let result = prism.extract(.failure(.test))
        #expect(result == .test)
    }

    @Test
    func `failurePrism extract returns nil from success`() {
        let prism = Result<Int, Failure>.prisms.failure
        let result = prism.extract(.success(42))
        #expect(result == nil)
    }
}

@Suite
struct `Prism Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}
