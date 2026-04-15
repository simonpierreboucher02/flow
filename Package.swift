// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FlowBoard",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "FlowBoard",
            path: "Sources",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
