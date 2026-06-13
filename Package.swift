// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "USBSound",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "USBSound",
            path: "Sources/USBSound"
        )
    ]
)
