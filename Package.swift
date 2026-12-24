// swift-tools-version:6.2
import PackageDescription

let package = Package(
    name: "MenuBarSwitch",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(name: "MenuBarSwitch"),
        .testTarget(name: "MenuBarSwitchTests", dependencies: ["MenuBarSwitch"]),
    ]
)
