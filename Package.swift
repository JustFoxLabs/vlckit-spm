// swift-tools-version: 5.9
import PackageDescription

// VLCKitSPM - Swift Package distribution of the VLCKit (libVLC) build used by the JustFox
// apps (FoxIPTV). This is a MODIFIED build of VLCKit 4.0.0-a28; see README.md for the
// LGPL notice and the corresponding modified source.
//
// fox.1 on the a28 base vends iOS + tvOS slices (device + simulator). It carries two libVLC
// patches on top of upstream's own series - a Picture-in-Picture delegate use-after-free fix, and
// FFmpeg's MLP decoder kept out of iOS-family builds as in earlier releases - plus teardown guards
// in the VLCKit Objective-C layer. It is built in release mode (compileAndBuildVLCKit.sh -r):
// libVLC is configured with --disable-debug, which defines NDEBUG, so its internal assert()s
// compile out, and the VLCKit framework is built in Xcode's Release configuration.
//
// Minimum OS is 15.0 for both platforms - verified with vtool: minos 15.0 on every slice.
//
// Rebased from the a24 base: upstream now covers the HTTP auth-struct initialisation, the
// NS_SWIFT_NAME header fix and the per-SDK minimum deployment target, and the release-mode build
// replaces the former -DNDEBUG patch.
//
// Modified source (LGPL-2.1-or-later):
//   VLCKit: https://code.videolan.org/JustFox/VLCKit/-/tree/f6240707d13b80eb8b7a7b0c1fca3200c4efb381
//   libVLC: https://code.videolan.org/JustFox/vlc/-/tree/a0cf299aebd1b232abb420432aa614498487bd51

let vlcBinary = Target.binaryTarget(
    name: "VLCKit",
    url: "https://github.com/JustFoxLabs/vlckit-spm/releases/download/4.0.0-alpha.28-fox.1/VLCKit.xcframework.zip",
    checksum: "8bb33def72b3b44694bf677862c1063f1b0e92914720a5a83b4e7cd09a838cc3"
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
