// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SafariRedirect",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "SafariRedirect",
            swiftSettings: [
                .swiftLanguageMode(.v5),
            ]
        ),
    ]
)
