// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GlassSkeleton",
    defaultLocalization: "en",
    platforms: [.iOS("26.0")],
    products: [
        .library(name: "GlassCore", targets: ["GlassCore"]),
        .library(name: "GlassUI", targets: ["GlassUI"]),
        .library(name: "GlassCalendar", targets: ["GlassCalendar"]),
    ],
    targets: [
        .target(name: "GlassCore", resources: [.process("Resources")]),
        .target(name: "GlassUI", dependencies: ["GlassCore"]),
        .target(name: "GlassCalendar", dependencies: ["GlassCore"]),
        .testTarget(name: "GlassCoreTests", dependencies: ["GlassCore"]),
        .testTarget(name: "GlassUITests", dependencies: ["GlassUI"]),
        .testTarget(name: "GlassCalendarTests", dependencies: ["GlassCalendar"]),
    ],
    swiftLanguageModes: [.v5]
)
