public protocol __OpticFieldAccessible {
    associatedtype Fields
    static var fields: Fields { get }
    #if !hasFeature(Embedded)
        static func __fieldIdentity(of keyPath: Swift::AnyKeyPath) -> __OpticFieldIdentity?
        static func __fieldName(of keyPath: Swift::AnyKeyPath) -> Swift::String?
    #endif
}

#if !hasFeature(Embedded)
    extension __OpticFieldAccessible {
        public static func __fieldIdentity(of keyPath: Swift::AnyKeyPath) -> __OpticFieldIdentity? {
            nil
        }

        public static func __fieldName(of keyPath: Swift::AnyKeyPath) -> Swift::String? {
            nil
        }
    }
#endif

extension Optic.Field {
    public typealias Accessible = __OpticFieldAccessible
}
