// swift-tools-version: 5.9
import PackageDescription

// VLCKitSPM - Swift Package distribution of the VLCKit (libVLC) build used by the JustFox
// apps (FoxIPTV). This is a MODIFIED build of VLCKit 4.0.0-b1; see README.md for the
// LGPL notice and the corresponding modified source.
//
// fox.2 on the b1 base vends iOS + tvOS slices (device + simulator). It carries three libVLC
// patches on top of upstream's own series - a Picture-in-Picture delegate use-after-free fix,
// FFmpeg's MLP decoder kept out of iOS-family builds as in earlier releases, and an optional
// source path mapping for the build script - plus teardown guards in the VLCKit Objective-C layer.
// It is built in release mode (compileAndBuildVLCKit.sh -r): libVLC is configured with
// --disable-debug, which defines NDEBUG, so its internal assert()s compile out, and the VLCKit
// framework is built in Xcode's Release configuration.
//
// Minimum OS is 15.0 for both platforms - verified with vtool: minos 15.0 on every slice.
//
// The b1 base is VLCKit master 56354b86 ("Distribute 4.0.0-b1 via SPM"; upstream has no git tag for
// b1). Its libVLC is pin cecd7211e plus upstream patches 0001-0012, which add the display-layer flush
// after any failure (vlc!11022, the video staying black after resuming) and the SMB/m3u fixes
// (vlc!10975, vlc!10976). Built with Xcode 27.3 (sdk 27.3).
//
// fox.2 is the code of fox.1 built again: source paths in log strings and debug info start with /vlckit.
//
// Modified source (LGPL-2.1-or-later):
//   VLCKit: https://code.videolan.org/JustFox/VLCKit/-/tree/cb4aba8508f435096812519039a1bbc6d6b919b0
//   libVLC: https://code.videolan.org/JustFox/vlc/-/tree/0349b50de31148da6cf9588b37952ffcc9d81f43

let vlcBinary = Target.binaryTarget(
    name: "VLCKit",
    url: "https://github.com/JustFoxLabs/vlckit-spm/releases/download/4.0.0-beta.1-fox.2/VLCKit.xcframework.zip",
    checksum: "09177f47f270de6cf5d776223ca3ec7f4287f81627d640fc99b1f36957a531f8"
)

let package = Package(
    name: "VLCKitSPM",
    platforms: [
        .iOS(.v15),
        .tvOS(.v15)
    ],
    products: [
        .library(name: "VLCKitSPM", targets: ["VLCKitSPM"])
    ],
    dependencies: [],
    targets: [
        vlcBinary,
        .target(
            name: "VLCKitSPM",
            dependencies: [.target(name: "VLCKit")],
            linkerSettings: [
                .linkedFramework("QuartzCore", .when(platforms: [.iOS])),
                .linkedFramework("CoreText", .when(platforms: [.iOS, .tvOS])),
                .linkedFramework("AVFoundation", .when(platforms: [.iOS, .tvOS])),
                .linkedFramework("Security", .when(platforms: [.iOS])),
                .linkedFramework("CFNetwork", .when(platforms: [.iOS])),
                .linkedFramework("AudioToolbox", .when(platforms: [.iOS, .tvOS])),
                .linkedFramework("OpenGLES", .when(platforms: [.iOS, .tvOS])),
                .linkedFramework("CoreGraphics", .when(platforms: [.iOS])),
                .linkedFramework("VideoToolbox", .when(platforms: [.iOS, .tvOS])),
                .linkedFramework("CoreMedia", .when(platforms: [.iOS, .tvOS])),
                .linkedLibrary("c++", .when(platforms: [.iOS, .tvOS])),
                .linkedLibrary("xml2", .when(platforms: [.iOS, .tvOS])),
                .linkedLibrary("z", .when(platforms: [.iOS, .tvOS])),
                .linkedLibrary("bz2", .when(platforms: [.iOS, .tvOS])),
                .linkedLibrary("iconv")
            ]
        )
    ]
)
