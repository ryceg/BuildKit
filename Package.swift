// swift-tools-version: 5.9
import PackageDescription

let strict: [SwiftSetting] = [.enableExperimentalFeature("StrictConcurrency")]

let package = Package(
    name: "BuildKit",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "BuildKitCore", targets: ["BuildKitCore"]),
        .library(name: "BuildKitUI", targets: ["BuildKitUI"]),
    ],
    targets: [
        .target(name: "BuildKitCore", resources: [.process("Resources")], swiftSettings: strict),
        .target(name: "BuildKitUI", dependencies: ["BuildKitCore"], swiftSettings: strict),
        .testTarget(name: "BuildKitCoreTests", dependencies: ["BuildKitCore"]),
        .testTarget(name: "BuildKitUITests", dependencies: ["BuildKitUI"]),
    ]
)
