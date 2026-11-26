// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "SQLiteMigrationManager.swift",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(name: "SQLiteMigrationManager", targets: ["SQLiteMigrationManager"])
    ],
    traits: [
        .trait(
            name: "SQLCipher",
            description: "Builds SQLite.swift against SQLCipher instead of the system SQLite"
        ),
        .default(enabledTraits: []),
    ],
    dependencies: [
        .package(
            url: "https://github.com/stephencelis/SQLite.swift.git",
            from: "0.17.0",
            traits: [
                .defaults,
                .trait(name: "SQLCipher", condition: .when(traits: ["SQLCipher"])),
            ]
        )
    ],
    targets: [
        .target(
            name: "SQLiteMigrationManager",
            dependencies: [.product(name: "SQLite", package: "SQLite.swift")],
            path: "Sources",
            sources: ["SQLiteMigrationManager.swift"]),
        .testTarget(
            name: "SQLiteMigrationManagerTests",
            dependencies: ["SQLiteMigrationManager"],
            path: "Tests",
            sources: ["SQLiteMigrationManagerTests.swift", "SQLCipherMigrationTests.swift"],
            resources: [
                .copy("resources/3_add-row.sql"),
                .copy("resources/Migrations.bundle"),
                .copy("resources/Migrations-names.bundle"),
                .copy("resources/Migrations_empty.bundle"),
            ])
    ],
    swiftLanguageModes: [.v5]
)
