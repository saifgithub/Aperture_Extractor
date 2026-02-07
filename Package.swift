// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "ApertureExtractor",
    platforms: [
        .macOS(.v12),
    ],
    products: [
        .executable(name: "ApertureExtractor", targets: ["ApertureExtractor"]),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "ApertureExtractor",
            path: "Sources/ApertureExtractor"
        ),
    ]
)
