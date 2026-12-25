// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "AlarmCore",
    platforms: [.macOS(.v12)],
    products: [
        .library(name: "AlarmCore", targets: ["AlarmCore"]),
    ],
    targets: [
        .target(name: "AlarmCore"),
        .testTarget(name: "AlarmCoreTests", dependencies: ["AlarmCore"]),
    ]
)
