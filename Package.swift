// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "pomodoro",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "pomodoro", targets: ["pomodoro"])
    ],
    dependencies: [
        .package(url: "https://github.com/stephencelis/SQLite.swift.git", from: "0.14.1")
    ],
    targets: [
        .executableTarget(
            name: "pomodoro",
            dependencies: [
                .product(name: "SQLite", package: "SQLite.swift")
            ],
            path: "Sources/pomodoro",
            resources: [
                .copy("../../Resources/Sounds")
            ]
        )
    ]
)
