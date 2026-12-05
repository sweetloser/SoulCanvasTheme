// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SoulCanvasTheme",
    defaultLocalization: "zh-Hans",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "SoulCanvasCore",
            targets: ["SoulCanvasCore"]
        ),
        .library(
            name: "SoulCanvasUIKit",
            targets: ["SoulCanvasUIKit"]
        ),
        .library(
            name: "SoulCanvasSwiftUI",
            targets: ["SoulCanvasSwiftUI"]
        ),
        .library(
            name: "SoulCanvasTheme",
            targets: ["SoulCanvasTheme"]
        )
    ],
    targets: [
        .target(
            name: "SoulCanvasCore",
            path: "Sources/SoulCanvasCore"
        ),
        .target(
            name: "SoulCanvasUIKit",
            dependencies: ["SoulCanvasCore"],
            path: "Sources/SoulCanvasUIKit"
        ),
        .target(
            name: "SoulCanvasSwiftUI",
            dependencies: ["SoulCanvasCore"],
            path: "Sources/SoulCanvasSwiftUI"
        ),
        .target(
            name: "SoulCanvasTheme",
            dependencies: [
                "SoulCanvasCore",
                "SoulCanvasUIKit",
                "SoulCanvasSwiftUI"
            ],
            path: "Sources/SoulCanvasTheme"
        ),
        .testTarget(
            name: "SoulCanvasThemeTests",
            dependencies: [
                "SoulCanvasCore",
                "SoulCanvasUIKit",
                "SoulCanvasSwiftUI"
            ],
            path: "Tests/SoulCanvasThemeTests"
        )
    ]
)
