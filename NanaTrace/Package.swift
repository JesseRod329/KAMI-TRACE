// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NanaTrace",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "NanaTrace",
            targets: ["NanaTrace"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "NanaTrace",
            dependencies: [],
            path: "NanaTrace",
            exclude: ["Info.plist"]
        ),
    ]
)
