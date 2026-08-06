// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MetalKitCore",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "MetalKitCore",
            targets: ["MetalKitCore"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "MetalKitCore",
            dependencies: [],
            resources: [
                // .metal файлы SPM компилирует автоматически в default.metallib
                // и кладёт в ресурсный бандл таргета — руками процессить не нужно.
            ]
        ),
        .testTarget(
            name: "MetalKitCoreTests",
            dependencies: ["MetalKitCore"]
        ),
    ]
)
