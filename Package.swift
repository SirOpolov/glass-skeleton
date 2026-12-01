// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GlassSkeleton",
    defaultLocalization: "en",
    platforms: [.iOS("26.0")],
    products: [
        .library(name: "GlassCore", targets: ["GlassCore"]),
        .library(name: "GlassUI", targets: ["GlassUI"]),
    ],
    targets: [
        .target(name: "GlassCore", resources: [.process("Resources")]),
        .target(name: "GlassUI", dependencies: ["GlassCore"]),
        .testTarget(name: "GlassCoreTests", dependencies: ["GlassCore"]),
        .testTarget(name: "GlassUITests", dependencies: ["GlassUI"]),
    ],
    swiftLanguageModes: [.v5]
)
