#if Macro
    @attached(member, names: named(Folds), named(folds))
    public macro Folds() =
        #externalMacro(
            module: "Optic_Macro_Plugin",
            type: "Fold.Macro"
        )
#endif
