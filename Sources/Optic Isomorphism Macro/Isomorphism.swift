#if Macro
    @attached(member, names: named(Isomorphisms), named(isomorphisms))
    public macro Isomorphism() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Isomorphism.Macro"
        )
#endif
