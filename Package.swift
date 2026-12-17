// swift-tools-version: 5.9
import PackageDescription

// VLCKitSPM - Swift Package distribution of the VLCKit (libVLC) build used by the JustFox
// apps (FoxIPTV). This is a MODIFIED build of VLCKit 4.0.0-b1; see README.md for the
// LGPL notice and the corresponding modified source.
//
// fox.1 on the b1 base vends iOS + tvOS slices (device + simulator). It carries two libVLC
// patches on top of upstream's own series - a Picture-in-Picture delegate use-after-free fix, and
// FFmpeg's MLP decoder kept out of iOS-family builds as in earlier releases - plus teardown guards
// in the VLCKit Objective-C layer. It is built in release mode (compileAndBuildVLCKit.sh -r):
// libVLC is configured with --disable-debug, which defines NDEBUG, so its internal assert()s
// compile out, and the VLCKit framework is built in Xcode's Release configuration.
//
// Minimum OS is 15.0 for both platforms - verified with vtool: minos 15.0 on every slice.
//
// The b1 base is VLCKit master 56354b86 ("Distribute 4.0.0-b1 via SPM"; upstream has no git tag for
// b1). Its libVLC is pin cecd7211e plus upstream patches 0001-0012, which add the display-layer flush
// after any failure (vlc!11022, the video staying black after resuming) and the SMB/m3u fixes
// (vlc!10975, vlc!10976). Our patches are unchanged from a28-fox.1. Built with Xcode 27.3 (sdk 27.3).
//
// Modified source (LGPL-2.1-or-later):
//   VLCKit: https://code.videolan.org/JustFox/VLCKit/-/tree/1db61fe5f5f69417c78cbdcd484aab15213e7dda
//   libVLC: https://code.videolan.org/JustFox/vlc/-/tree/b3ea4f34047cab33cfe9cdafeff04f11e6891754

let vlcBinary = Target.binaryTarget(
    name: "VLCKit",
    url: "https://github.com/JustFoxLabs/vlckit-spm/releases/download/4.0.0-beta.1-fox.1/VLCKit.xcframework.zip",
    checksum: "e6f574a0c2144a0e863c98657cd9b152fccdfd45fcab435d1aa62beb3b26fd3e"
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
