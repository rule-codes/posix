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
        .library(name: "POSIX", targets: ["POSIX"]),

        .library(name: "POSIX Kernel Descriptor", targets: ["POSIX Kernel Descriptor"]),
        .library(name: "POSIX Kernel File", targets: ["POSIX Kernel File"]),
        .library(name: "POSIX Kernel Directory", targets: ["POSIX Kernel Directory"]),
        .library(name: "POSIX Kernel Lock", targets: ["POSIX Kernel Lock"]),
        .library(name: "POSIX Kernel Poll", targets: ["POSIX Kernel Poll"]),
        .library(name: "POSIX Kernel Socket", targets: ["POSIX Kernel Socket"]),
        .library(name: "POSIX Kernel Memory", targets: ["POSIX Kernel Memory"]),
        .library(name: "POSIX Kernel Signal", targets: ["POSIX Kernel Signal"]),
        .library(name: "POSIX Kernel Process", targets: ["POSIX Kernel Process"]),
        .library(name: "POSIX Kernel Thread", targets: ["POSIX Kernel Thread"]),
        .library(name: "POSIX Kernel Terminal", targets: ["POSIX Kernel Terminal"]),
        .library(name: "POSIX Kernel Environment", targets: ["POSIX Kernel Environment"]),
        .library(name: "POSIX Kernel System", targets: ["POSIX Kernel System"]),
        .library(name: "POSIX Kernel Glob", targets: ["POSIX Kernel Glob"]),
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
        .trait(name: "Loader", description: "Dynamic library loader (dlopen/dlsym), glue to loader (POSIX Loader)"),
        .trait(name: "Glob", description: "Glob pattern matching over the file system (POSIX Kernel Glob)"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/string", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/glob",
            branch: "main",
            traits: ["Parser"]
        ),
        .package(
            url: "https://github.com/rule-codes/iso-9945",
            branch: "main",
            traits: ["File", "Socket", "Directory", "Environment", "Lock", "Clock", "Terminal", .trait(name: "Loader", condition: .when(traits: ["Loader"]))]
        ),
    ],
    targets: [

        .target(
            name: "POSIX",
            dependencies: [
                .product(name: "Error", package: "error"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),

                .product(name: "ISO 9945", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Descriptor",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "Error", package: "error"),
            ]
        ),

        .target(
            name: "POSIX Kernel File",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Directory",
            dependencies: [
                .target(name: "POSIX"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Directory", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Lock",
            dependencies: [
                .target(name: "POSIX"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Lock", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Poll",
            dependencies: [
                .target(name: "POSIX"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Clock", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Poll", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Socket",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Poll", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Memory",
            dependencies: [
                .target(name: "POSIX"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Memory", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Signal",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Process",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Process", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Thread",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Thread", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Terminal",
            dependencies: [
                .target(name: "POSIX"),
                .target(name: "POSIX Kernel Descriptor"),
                .product(name: "ISO 9945 Kernel Terminal", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Environment",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Environment", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel System",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel System", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Kernel Glob",
            dependencies: [
                .product(name: "String", package: "string", condition: .when(traits: ["Glob"])),
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Directory", package: "iso-9945", condition: .when(traits: ["Glob"])),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945", condition: .when(traits: ["Glob"])),

                .product(name: "ISO 9945 Glob", package: "iso-9945", condition: .when(traits: ["Glob"])),
                .product(name: "Glob", package: "glob", condition: .when(traits: ["Glob"])),
            ]
        ),

        .target(
            name: "POSIX Kernel Identity",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945 Kernel Identity", package: "iso-9945"),
            ]
        ),

        .target(
            name: "POSIX Loader",
            dependencies: [
                .target(name: "POSIX"),
                .product(name: "ISO 9945", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "ISO 9945 Loader", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
            ]
        ),

        .target(
            name: "POSIX Test Support",
            dependencies: [
                .target(name: "POSIX Kernel Glob")
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "POSIX Kernel Descriptor Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Descriptor"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel File Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel File"),
                .target(name: "POSIX Test Support"),
                .product(name: "ISO 9945", package: "iso-9945"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Glob Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Glob"),
                .target(name: "POSIX Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Poll Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel File"),
                .target(name: "POSIX Kernel Poll"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Process Tests",
            dependencies: [
                .target(name: "POSIX Kernel Process")
            ]
        ),

        .testTarget(
            name: "POSIX Kernel System Tests",
            dependencies: [
                .target(name: "POSIX Kernel System")
            ]
        ),
        .testTarget(
            name: "POSIX Kernel Directory Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Directory"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Directory", package: "iso-9945"),
                .product(name: "String", package: "string"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Environment Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Environment"),
                .product(name: "ISO 9945 Kernel Environment", package: "iso-9945"),
                .product(name: "String", package: "string"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Identity Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Identity"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Identity", package: "iso-9945"),
                .product(name: "String", package: "string"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Signal Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Signal"),
                .target(name: "POSIX Kernel Thread"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Signal", package: "iso-9945"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Thread Tests",
            dependencies: [
                .target(name: "POSIX Kernel Thread"),
                .product(name: "ISO 9945 Kernel Thread", package: "iso-9945"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Terminal Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Terminal"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Terminal", package: "iso-9945"),
            ]
        ),

        .testTarget(
            name: "POSIX Loader Tests",
            dependencies: [
                .target(name: "POSIX Loader"),
                .product(name: "ISO 9945 Loader", package: "iso-9945", condition: .when(traits: ["Loader"])),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Lock Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Lock"),
                .target(name: "POSIX Kernel File"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Lock", package: "iso-9945"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Memory Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Memory"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Memory", package: "iso-9945"),
            ]
        ),

        .testTarget(
            name: "POSIX Kernel Socket Tests",
            dependencies: [
                .product(name: "ISO 9945 C Library", package: "iso-9945"),
                .target(name: "POSIX Kernel Poll"),
                .target(name: "POSIX Kernel Socket"),
                .product(name: "Error", package: "error"),
                .product(name: "ISO 9945", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel File", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket", package: "iso-9945"),
                .product(name: "ISO 9945 Kernel Socket Address", package: "iso-9945"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
