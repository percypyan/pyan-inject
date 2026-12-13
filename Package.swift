// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "pyan-inject",
	platforms: [
		.iOS(.v18),
		.macOS(.v15),
		.macCatalyst(.v18),
		.tvOS(.v18),
		.watchOS(.v11),
		.visionOS(.v2)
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
