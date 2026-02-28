// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "InputMethodLocker",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(
            name: "InputMethodLocker",
            path: "Sources/InputMethodLocker",
            linkerSettings: [
                .linkedFramework("Carbon"),
                .linkedFramework("AppKit"),
            ]
        ),
    ]
)
