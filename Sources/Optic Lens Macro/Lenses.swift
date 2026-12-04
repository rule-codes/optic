#if Macro
    @attached(member, names: named(Lenses), named(lenses))
    public macro Lenses() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Lens.Macro"
        )
#endif
