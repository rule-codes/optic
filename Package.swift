// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "optic",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Optic", targets: ["Optic"]),
        .library(name: "Optic Algebra Integration", targets: ["Optic Algebra Integration"]),
        .library(name: "Optic Case Macro", targets: ["Optic Case Macro"]),
        .library(name: "Optic Field Macro", targets: ["Optic Field Macro"]),
        .library(name: "Optic Fold Macro", targets: ["Optic Fold Macro"]),
        .library(name: "Optic Isomorphism Macro", targets: ["Optic Isomorphism Macro"]),
        .library(name: "Optic Lens Macro", targets: ["Optic Lens Macro"]),
        .library(name: "Optic Prism Macro", targets: ["Optic Prism Macro"]),
        .library(name: "Optic Test Support", targets: ["Optic Test Support"]),
        .library(name: "Optic Traversal Macro", targets: ["Optic Traversal Macro"]),
    ],
    traits: [
        .trait(name: "Bifunctor", description: "Bifunctor distributivity isomorphism in Optic Algebra Integration"),
        .trait(name: "Macro", description: "The macros of the Optic <Kind> Macro products and their implementation"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/compiler", branch: "main"),
        .package(url: "https://github.com/rule-codes/bifunctor", branch: "main"),
        .package(url: "https://github.com/rule-codes/algebra", branch: "main", traits: [.defaults, "Syntax"]),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/coproduct", branch: "main", traits: [.defaults, "Syntax"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Optic",
            dependencies: [
                .product(name: "Either", package: "either")
            ],
            path: "Sources/Optic",
            swiftSettings: [.enableExperimentalFeature("MoveOnlyTuples")]
        ),
        .target(
            name: "Optic Test Support",
            dependencies: [
                .target(name: "Optic"),
                .product(name: "Algebra Test Support", package: "algebra"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Optic Tests",
            dependencies: [
                .target(name: "Optic"),
                .target(name: "Optic Test Support"),
                .product(name: "Either", package: "either"),
                .product(name: "Compiler Test Support", package: "compiler"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Tests/Optic Tests",
            resources: [.copy("Fixtures")],
            swiftSettings: [.enableExperimentalFeature("MoveOnlyTuples")]
        ),
        .target(
            name: "Optic Algebra Integration",
            dependencies: [
                .target(name: "Optic"),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Bifunctor"])),
                .product(name: "Bifunctor", package: "bifunctor", condition: .when(traits: ["Bifunctor"])),
                .product(name: "Either", package: "either", condition: .when(traits: ["Bifunctor"])),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Bifunctor"])),
            ]
        ),
        .testTarget(
            name: "Optic Algebra Integration Tests",
            dependencies: [
                .target(name: "Optic Algebra Integration"),
                .target(name: "Optic Lens Macro"),
                .target(name: "Optic Isomorphism Macro"),
                .target(name: "Optic Prism Macro"),
                .product(name: "Algebra Test Support", package: "algebra", condition: .when(traits: ["Bifunctor"])),
                .product(name: "Either", package: "either", condition: .when(traits: ["Bifunctor"])),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Bifunctor"])),
            ]
        ),
        .macro(
            name: "Optic Macro Plugin",
            dependencies: [
                .product(name: "Coproduct Syntax", package: "coproduct", condition: .when(traits: ["Macro"])),
                .product(name: "Algebra Shape Syntax", package: "algebra", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
        .target(
            name: "Optic Case Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
                .target(name: "Optic Fold Macro"),
                .target(name: "Optic Prism Macro"),
            ]
        ),
        .testTarget(
            name: "Optic Case Macro Tests",
            dependencies: [
                .target(name: "Optic Case Macro"),
                .target(name: "Optic Macro Plugin"),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
        .target(
            name: "Optic Field Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
            ]
        ),
        .testTarget(
            name: "Optic Field Macro Tests",
            dependencies: [
                .target(name: "Optic Field Macro"),
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
        .target(
            name: "Optic Fold Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
            ]
        ),
        .testTarget(
            name: "Optic Fold Macro Tests",
            dependencies: [
                .target(name: "Optic Fold Macro"),
                .target(name: "Optic Macro Plugin"),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
        .target(
            name: "Optic Isomorphism Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
            ]
        ),
        .testTarget(
            name: "Optic Isomorphism Macro Tests",
            dependencies: [
                .target(name: "Optic Isomorphism Macro"),
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "Algebra Shape Syntax", package: "algebra", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
        .target(
            name: "Optic Lens Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
            ]
        ),
        .testTarget(
            name: "Optic Lens Macro Tests",
            dependencies: [
                .target(name: "Optic Lens Macro"),
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "Algebra Shape Syntax", package: "algebra", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
        .target(
            name: "Optic Prism Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
            ]
        ),
        .testTarget(
            name: "Optic Prism Macro Tests",
            dependencies: [
                .target(name: "Optic Prism Macro"),
                .target(name: "Optic Macro Plugin"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacroExpansion", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntaxMacrosGenericTestSupport", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "Compiler Test Support", package: "compiler"),
                .product(name: "Either", package: "either", condition: .when(traits: ["Macro"])),
                .target(name: "Optic", condition: .when(traits: ["Macro"])),
            ],
            resources: [.copy("Fixtures")],
            swiftSettings: [.enableExperimentalFeature("MoveOnlyTuples")]
        ),
        .target(
            name: "Optic Traversal Macro",
            dependencies: [
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
                .target(name: "Optic Lens Macro"),
            ]
        ),
        .testTarget(
            name: "Optic Traversal Macro Tests",
            dependencies: [
                .target(name: "Optic Traversal Macro"),
                .target(name: "Optic Macro Plugin"),
                .target(name: "Optic"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macro"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macro"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
