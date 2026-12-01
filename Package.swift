// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "posix",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [

        .library(
            name: "POSIX Kernel",
            targets: ["POSIX Kernel"]
        ),

        .library(name: "POSIX Kernel Descriptor", targets: ["POSIX Kernel Descriptor"]),
        .library(name: "POSIX Kernel File", targets: ["POSIX Kernel File"]),
        .library(name: "POSIX Kernel Directory", targets: ["POSIX Kernel Directory"]),
        .library(name: "POSIX Kernel Lock", targets: ["POSIX Kernel Lock"]),
        .library(name: "POSIX Kernel Poll", targets: ["POSIX Kernel Poll"]),
        .library(name: "POSIX Kernel Socket", targets: ["POSIX Kernel Socket"]),
        .library(name: "POSIX Kernel Socket Address", targets: ["POSIX Kernel Socket Address"]),
        .library(name: "POSIX Kernel Memory", targets: ["POSIX Kernel Memory"]),
        .library(name: "POSIX Kernel Signal", targets: ["POSIX Kernel Signal"]),
        .library(name: "POSIX Kernel Process", targets: ["POSIX Kernel Process"]),
        .library(name: "POSIX Kernel Thread", targets: ["POSIX Kernel Thread"]),
        .library(name: "POSIX Kernel Terminal", targets: ["POSIX Kernel Terminal"]),
        .library(name: "POSIX Kernel Environment", targets: ["POSIX Kernel Environment"]),
        .library(name: "POSIX Kernel System", targets: ["POSIX Kernel System"]),
        .library(name: "POSIX Kernel Glob", targets: ["POSIX Kernel Glob"]),
        .library(name: "POSIX Kernel Clock", targets: ["POSIX Kernel Clock"]),
        .library(name: "POSIX Kernel Time", targets: ["POSIX Kernel Time"]),
        .library(name: "POSIX Kernel Identity", targets: ["POSIX Kernel Identity"]),

        .library(
            name: "POSIX Loader",
            targets: ["POSIX Loader"]
        ),

        .library(
            name: "POSIX Test Support",
            targets: ["POSIX Test Support"]
        ),
    ],
    traits: [
        .trait(name: "Loader", description: "Dynamic library loader (dlopen/dlsym)")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader-vocabulary",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/glob",
            branch: "main",
            traits: ["Parser"]
        ),
        .package(
            url: "https://github.com/rule-codes/either",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: [.trait(name: "Loader", condition: .when(traits: ["Loader"]))]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Lock", "Map", "Shared"]),
    ],
    targets: [

        .target(
            name: "POSIX Core",
            dependencies: [
                .product(name: "Error", package: "error"),

                .product(name: "ISO 9945 Core", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Descriptor",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel File",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "POSIX Core"),
                .product(name: "Path", package: "path"),
                .product(name: "Either", package: "either"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Directory",
            dependencies: [
                .target(name: "POSIX Core"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Directory", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Lock",
            dependencies: [
                .target(name: "POSIX Core"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Lock", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Poll",
            dependencies: [
                .target(name: "POSIX Core"),
                .target(name: "POSIX Kernel Clock"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Poll", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Socket",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Poll", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Socket Address",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Memory",
            dependencies: [
                .target(name: "POSIX Core"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Memory", package: "iso-9945"),
                .product(name: "Memory", package: "memory"),
            ]
        ),

        .target(
            name: "POSIX Kernel Signal",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Process",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Thread",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Thread", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Terminal",
            dependencies: [
                .target(name: "POSIX Core"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Terminal", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Environment",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Environment", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel System",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Glob",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "Path", package: "path"),
                .product(name: "ISO 9945 Kernel Directory", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),

                .product(name: "ISO 9945 Glob", package: "iso-9945"),
                .product(name: "Glob", package: "glob"),
            ]
        ),

        .target(
            name: "POSIX Kernel Clock",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Clock", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Time",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Time", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Identity",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Kernel Identity", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel",
            dependencies: [
                .target(name: "POSIX Core"),
                .target(name: "POSIX Kernel Descriptor"),
                .target(name: "POSIX Kernel File"),
                .target(name: "POSIX Kernel Directory"),
                .target(name: "POSIX Kernel Lock"),
                .target(name: "POSIX Kernel Poll"),
                .target(name: "POSIX Kernel Socket"),
                .target(name: "POSIX Kernel Socket Address"),
                .target(name: "POSIX Kernel Memory"),
                .target(name: "POSIX Kernel Signal"),
                .target(name: "POSIX Kernel Process"),
                .target(name: "POSIX Kernel Thread"),
                .target(name: "POSIX Kernel Terminal"),
                .target(name: "POSIX Kernel Environment"),
                .target(name: "POSIX Kernel System"),
                .target(name: "POSIX Kernel Glob"),
                .target(name: "POSIX Kernel Clock"),
                .target(name: "POSIX Kernel Time"),
                .target(name: "POSIX Kernel Identity"),
            ]
        ),

        .target(
            name: "POSIX Loader",
            dependencies: [
                .target(name: "POSIX Core"),
                .product(name: "ISO 9945 Core", package: "iso-9945"),
                .product(name: "ISO 9945 Loader", package: "iso-9945"),
                .product(name: "Loader Vocabulary", package: "loader-vocabulary"),
            ]
        ),

        .target(
            name: "POSIX Test Support",
            dependencies: [
                .target(name: "POSIX Kernel"),
                .target(name: "POSIX Loader"),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "POSIX Kernel Tests",
            dependencies: [
                .target(name: "POSIX Kernel"),
                .target(name: "POSIX Test Support"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
