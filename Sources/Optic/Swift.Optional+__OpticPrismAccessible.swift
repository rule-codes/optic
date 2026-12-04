extension Swift::Optional: __OpticPrismAccessible where Wrapped: Copyable & Escapable {
    public static var prisms: __OpticOptionalPrisms<Wrapped> { .init() }
}
