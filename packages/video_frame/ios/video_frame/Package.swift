// swift-tools-version: 5.9
// Plugin propio de eAuction 2.0 (16-Nov-2026), como volume_keys: la app compila iOS con Swift Package Manager y sin Podfile.
import PackageDescription

let package = Package(
    name: "video_frame",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "video-frame", targets: ["video_frame"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "video_frame",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [.process("PrivacyInfo.xcprivacy")]
        )
    ]
)
