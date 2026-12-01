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
        .library(name: "GlassLock", targets: ["GlassLock"]),
        .library(name: "GlassMail", targets: ["GlassMail"]),
    ],
    targets: [
        .target(name: "GlassCore", resources: [.process("Resources")]),
        .target(name: "GlassUI", dependencies: ["GlassCore"]),
        .target(name: "GlassCalendar", dependencies: ["GlassUI"]),
        .target(name: "GlassLock", dependencies: ["GlassUI"]),
        .target(name: "GlassMail", dependencies: ["GlassCore"]),
        .testTarget(name: "GlassCoreTests", dependencies: ["GlassCore"]),
        .testTarget(name: "GlassUITests", dependencies: ["GlassUI"]),
        .testTarget(name: "GlassCalendarTests", dependencies: ["GlassCalendar"]),
        .testTarget(name: "GlassMailTests", dependencies: ["GlassMail"]),
    ],
    swiftLanguageModes: [.v5]
)
