// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "DBCoordinators",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "Coordinators", targets: ["Coordinators"]),
        .library(name: "CoordinatorsUIKit", targets: ["CoordinatorsUIKit"]),
        .library(name: "CoordinatorsSwiftUI", targets: ["CoordinatorsSwiftUI"])
    ],
    targets: [
        .target(name: "Coordinators"),
        .target(name: "CoordinatorsUIKit", dependencies: ["Coordinators"]),
        .target(name: "CoordinatorsSwiftUI", dependencies: ["Coordinators"]),
        .testTarget(name: "CoordinatorsTests", dependencies: ["Coordinators"]),
        .testTarget(name: "CoordinatorsUIKitTests", dependencies: ["CoordinatorsUIKit"]),
        .testTarget(name: "CoordinatorsSwiftUITests", dependencies: ["CoordinatorsSwiftUI"])
    ]
)
