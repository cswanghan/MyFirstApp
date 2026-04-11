//
//  Package.swift
//  MyFirstApp
//
//  Swift Package Manager configuration for testing
//

import PackageDescription

let package = Package(
    name: "MyFirstApp",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "MyFirstApp",
            targets: ["MyFirstApp"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/Quick/Quick.git", from: "6.0.0"),
        .package(url: "https://github.com/Quick/Nimble.git", from: "12.0.0")
    ],
    targets: [
        .target(
            name: "MyFirstApp",
            dependencies: [],
            path: "."
        ),
        .testTarget(
            name: "MyFirstAppTests",
            dependencies: [
                "MyFirstApp",
                .product(name: "Quick", package: "Quick"),
                .product(name: "Nimble", package: "Nimble")
            ],
            path: "."
        )
    ]
)
