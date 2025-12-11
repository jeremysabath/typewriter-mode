// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TypewriterMode",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "TypewriterMode",
            path: "Sources/TypewriterMode"
        )
    ]
)
