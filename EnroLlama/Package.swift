// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "EnroLlama",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "EnroLlama", targets: ["EnroLlama"])
    ],
    targets: [
        .executableTarget(
            name: "EnroLlama",
            path: "Sources",
            resources: [.process("Assets")]
        )
    ]
)
