// swift-tools-version: 6.0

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
        .target(name: "Coordinators", swiftSettings: [.swiftLanguageMode(.v5)]),
        .target(
            name: "CoordinatorsUIKit",
            dependencies: ["Coordinators"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "CoordinatorsSwiftUI",
            dependencies: ["Coordinators"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "CoordinatorsTests",
            dependencies: ["Coordinators"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "CoordinatorsUIKitTests",
            dependencies: ["CoordinatorsUIKit"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "CoordinatorsSwiftUITests",
            dependencies: ["CoordinatorsSwiftUI"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
