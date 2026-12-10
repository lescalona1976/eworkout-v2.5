// swift-tools-version: 5.9
// Copia local de ed_screen_recorder para la 2.0 (13-Nov-2026): la app compila iOS con Swift Package Manager y sin Podfile.
import PackageDescription

let package = Package(
    name: "ed_screen_recorder",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "ed-screen-recorder", targets: ["ed_screen_recorder"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "ed_screen_recorder",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [.process("PrivacyInfo.xcprivacy")]
        )
    ]
)
