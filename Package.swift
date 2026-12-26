// swift-tools-version: 6.0
// Lets the app's logic be tested from the command line with `swift test`.
import PackageDescription

let package = Package(
    name: "LiquidCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "LiquidCore", path: "DetailersDilutions/Core"),
        .testTarget(name: "LiquidCoreTests", dependencies: ["LiquidCore"]),
    ]
)
