// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RecaptchaWrapper",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        // Dynamic library is required — swift-dotnet-bindings only supports dynamic xcframeworks
        .library(
            name: "RecaptchaWrapper",
            type: .dynamic,
            targets: ["RecaptchaWrapper"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/GoogleCloudPlatform/recaptcha-enterprise-mobile-sdk",
            .upToNextMajor(from: "18.10.0")
        )
    ],
    targets: [
        .target(
            name: "RecaptchaWrapper",
            dependencies: [
                .product(name: "RecaptchaEnterprise", package: "recaptcha-enterprise-mobile-sdk")
            ]
        )
    ]
)
