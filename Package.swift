// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "pyan-inject",
	platforms: [
		.iOS(.v17),
		.macOS(.v14),
		.macCatalyst(.v17),
		.tvOS(.v17),
		.watchOS(.v10),
		.visionOS(.v1)
	],
    products: [
        .library(
            name: "PyanInject",
            targets: ["PyanInject"]
        ),
    ],
    targets: [
        .target(
            name: "PyanInject"
        ),
        .testTarget(
            name: "PyanInjectTests",
            dependencies: ["PyanInject"]
        ),
    ]
)
