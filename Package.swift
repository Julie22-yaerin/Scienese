// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Scienese",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "ScieneseCore",
            targets: ["ScieneseCore"]
        ),
        .executable(
            name: "ScieneseApp",
            targets: ["ScieneseApp"]
        )
    ],
    targets: [
        .target(
            name: "ScieneseCore",
            path: "Sources/ScieneseCore"
        ),
        .executableTarget(
            name: "ScieneseApp",
            dependencies: ["ScieneseCore"],
            path: "Sources/ScieneseApp"
        ),
        .executableTarget(
            name: "ScieneseTestRunner",
            dependencies: ["ScieneseCore"],
            path: "Sources/ScieneseTestRunner"
        ),
        .testTarget(
            name: "ScieneseCoreTests",
            dependencies: ["ScieneseCore"],
            path: "Tests/ScieneseCoreTests"
        )
    ]
)
