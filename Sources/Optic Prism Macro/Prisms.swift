#if Macro
    @attached(member, names: named(Prisms), named(prisms))
    @attached(extension, conformances: __OpticPrismAccessible)
    public macro Prisms() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Prism.Macro"
        )
#endif
