// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SwiftQOI",
    platforms: [.macOS(.v26), .iOS(.v26), .tvOS(.v26), .macCatalyst(.v26), .watchOS(.v26), .visionOS(.v26)],
    products: [
        .library(
            name: "SwiftQOI",
            targets: ["SwiftQOI"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/LuizZak/swift-libpng.git", branch: "master"),
    ],
    targets: [
        .target(
            name: "SwiftQOI",
            dependencies: []
        ),
        .testTarget(
            name: "SwiftQOITests",
            dependencies: ["SwiftQOI", .product(name: "LibPNG", package: "swift-libpng")],
            resources: [
                .copy("TestFixtureImages/dice.png"),
                .copy("TestFixtureImages/dice.qoi"),
                .copy("TestFixtureImages/edgecase.png"),
                .copy("TestFixtureImages/edgecase.qoi"),
                .copy("TestFixtureImages/kodim10.png"),
                .copy("TestFixtureImages/kodim10.qoi"),
                .copy("TestFixtureImages/kodim23.png"),
                .copy("TestFixtureImages/kodim23.qoi"),
                .copy("TestFixtureImages/qoi_logo.png"),
                .copy("TestFixtureImages/qoi_logo.qoi"),
                .copy("TestFixtureImages/testcard_rgba.png"),
                .copy("TestFixtureImages/testcard_rgba.qoi"),
                .copy("TestFixtureImages/testcard.png"),
                .copy("TestFixtureImages/testcard.qoi"),
                .copy("TestFixtureImages/wikipedia_008.png"),
                .copy("TestFixtureImages/wikipedia_008.qoi"),
            ]
        ),
    ]
)
