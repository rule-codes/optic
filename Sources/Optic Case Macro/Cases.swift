#if Macro
    @attached(member, names: named(Cases), named(cases))
    public macro Cases() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Case.Macro"
        )
#endif
