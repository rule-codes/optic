# optic

Use this package to read, replace, match or transform part of a value without writing the code that rebuilds the whole by hand.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/optic", branch: "main")`
- `.product(name: "Optic", package: "optic")`
- `.product(name: "Optic Algebra Integration", package: "optic")`
- `.product(name: "Optic Case Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line
- `.product(name: "Optic Field Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line
- `.product(name: "Optic Fold Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line
- `.product(name: "Optic Isomorphism Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line
- `.product(name: "Optic Lens Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line
- `.product(name: "Optic Prism Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line
- `.product(name: "Optic Traversal Macro", package: "optic")`, which needs `traits: ["Macro"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

## Products

- `Optic` (library)
- `Optic Algebra Integration` (library)
- `Optic Case Macro` (library)
- `Optic Field Macro` (library)
- `Optic Fold Macro` (library)
- `Optic Isomorphism Macro` (library)
- `Optic Lens Macro` (library)
- `Optic Prism Macro` (library)
- `Optic Traversal Macro` (library)

## Traits

- `Bifunctor`
- `Macro`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Optic

- `Optic` (enum)
- `Optic.Adapter` (struct)
- `Optic.Affine` (struct)
- `Optic.Case` (struct)
- `Optic.Field` (struct)
- `Optic.Field.Accessible` (typealias)
- `Optic.Field.Identity` (typealias)
- `Optic.Fold` (struct)
- `Optic.Isomorphism` (struct)
- `Optic.Isomorphism.Partial` (struct)
- `Optic.Lens` (struct)
- `Optic.Lens.Sendable` (struct)
- `Optic.Prism` (struct)
- `Optic.Prism.Accessible` (typealias)
- `Optic.Prism.Sendable` (struct)
- `Optic.Setter` (struct)
- `Optic.Traversal` (struct)
- `Optic.Traversal.Bazaar` (struct)

### Optic_Case_Macro

- `Cases()` (macro)

### Optic_Field_Macro

- `Fields()` (macro)

### Optic_Fold_Macro

- `Folds()` (macro)

### Optic_Isomorphism_Macro

- `Isomorphism()` (macro)

### Optic_Lens_Macro

- `Lenses()` (macro)

### Optic_Prism_Macro

- `Prisms()` (macro)

### Optic_Traversal_Macro

- `Traversals()` (macro)
