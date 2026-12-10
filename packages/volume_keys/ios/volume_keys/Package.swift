// swift-tools-version: 5.9
// Plugin propio de eAuction 2.0 (13-Nov-2026): la app compila iOS con Swift Package Manager y sin Podfile.
import PackageDescription

let package = Package(
    name: "volume_keys",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "volume-keys", targets: ["volume_keys"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "volume_keys",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [.process("PrivacyInfo.xcprivacy")]
        )
    ]
)
