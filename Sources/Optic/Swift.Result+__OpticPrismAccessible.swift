extension Swift::Result: __OpticPrismAccessible where Success: Copyable & Escapable {
    public static var prisms: __OpticResultPrisms<Success, Failure> { .init() }
}
