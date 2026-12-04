#if Macro
    @attached(member, names: named(Traversals), named(traversals))
    public macro Traversals() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Traversal.Macro"
        )
#endif
