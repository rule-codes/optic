#if Macro
    @attached(member, names: named(Fields), named(fields), named(__fieldIdentity), named(__fieldName))
    @attached(extension, conformances: __OpticFieldAccessible)
    public macro Fields() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Field.Macro"
        )
#endif
