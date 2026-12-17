// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "OpenCaps",
    platforms: [
        .macOS("14.0")
    ],
    products: [
        .executable(name: "OpenCaps", targets: ["OpenCaps"]),
        .executable(name: "opencaps-helper", targets: ["OpenCapsHelper"])
    ],
    targets: [
        .target(
            name: "OpenCapsCore",
            path: "Sources/OpenCapsCore"
        ),
        .executableTarget(
            name: "OpenCaps",
            dependencies: ["OpenCapsCore"],
            path: "Sources/OpenCaps"
        ),
        .executableTarget(
            name: "OpenCapsHelper",
            dependencies: ["OpenCapsCore"],
            path: "Sources/OpenCapsHelper"
        ),
        .testTarget(
            name: "OpenCapsTests",
            dependencies: ["OpenCapsCore"],
            path: "Tests/OpenCapsTests"
        )
    ],
    swiftLanguageVersions: [.v5]
)
