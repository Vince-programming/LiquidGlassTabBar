// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LiquidGlassTabBar",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "LiquidGlassTabBar",
            targets: ["LiquidGlassTabBar"]
        ),
    ],
    targets: [
        .target(
            name: "LiquidGlassTabBar"
        ),
    ]
)
