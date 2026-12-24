// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "apple-swift-numerics",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ComplexModule", targets: ["ComplexModule"]),
        .library(name: "Numerics", targets: ["Numerics"]),
        .library(name: "RealModule", targets: ["RealModule"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/numeric", branch: "main")
    ],
    targets: [
        .target(
            name: "ComplexModule",
            dependencies: [
                .target(name: "RealModule")
            ]
        ),
        .target(
            name: "Numerics",
            dependencies: [
                .target(name: "ComplexModule"),
                .target(name: "RealModule"),
            ]
        ),
        .target(
            name: "RealModule",
            dependencies: [
                .product(name: "Numeric", package: "numeric")
            ]
        ),
        .target(name: "_NumericsShims"),
        .target(
            name: "_TestSupport",
            dependencies: [
                .target(name: "Numerics"),
                .target(name: "ComplexModule"),
                .target(name: "RealModule"),
                .target(name: "_NumericsShims"),
            ]
        ),
        .testTarget(
            name: "ComplexTests",
            dependencies: [
                .target(name: "_TestSupport"),
                .target(name: "Numerics"),
                .target(name: "ComplexModule"),
                .target(name: "RealModule"),
            ],
            exclude: ["CMakeLists.txt"]
        ),
        .testTarget(
            name: "RealTests",
            dependencies: [
                .target(name: "_TestSupport"),
                .target(name: "RealModule"),
            ],
            exclude: ["CMakeLists.txt"]
        ),
        .testTarget(
            name: "Numerics Fork Tests",
            dependencies: [
                .target(name: "Numerics"),
                .target(name: "ComplexModule"),
                .target(name: "RealModule"),
            ],
            path: "Fork Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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

// The original's own test targets, and the target that supports them, keep the original's settings.
let original: Set<String> = ["_TestSupport", "ComplexTests", "RealTests"]

for target in package.targets where original.contains(target.name) {
    target.swiftSettings = [.swiftLanguageMode(.v5)]
}

for target in package.targets where target.type == .test && !original.contains(target.name) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}
