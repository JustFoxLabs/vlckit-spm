# VLCKitSPM

Swift Package distribution of the VLCKit (libVLC) build used by the [FoxIPTV](https://foxiptv.app)
apps by JustFox Labs.

This package vends a **modified build of VLCKit `4.0.0-a28`** as a binary `VLCKit.xcframework`
(**iOS + tvOS**, device + simulator). The modifications fix crashes that occur on rapid live-TV
channel switching and during Picture-in-Picture teardown.

**Minimum deployment target is 15.0** for both platforms. Xcode 27 declines to archive anything
below 15.0, so the binary requires it.

## Usage

Add the package to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/JustFoxLabs/vlckit-spm", exact: "4.0.0-alpha.28-fox.1")
```

Then add the `VLCKitSPM` product to the target that needs it:

```swift
.target(
    name: "YourTarget",
    dependencies: [
        .product(name: "VLCKitSPM", package: "vlckit-spm")
    ]
)
```

In Xcode instead: **File > Add Package Dependencies…**, enter the URL above, pin the exact
version, and add the `VLCKitSPM` library to your app target.

Then import the module in source:

```swift
import VLCKitSPM
```

## License & modified source (LGPL-2.1-or-later)

VLCKit and libVLC are licensed under the **GNU Lesser General Public License, version 2.1 or
later**. The binary in this package is a **modified** build. In accordance with the LGPL, the
complete corresponding modified source is publicly available:

- **VLCKit:** https://code.videolan.org/JustFox/VLCKit/-/tree/f6240707d13b80eb8b7a7b0c1fca3200c4efb381
- **libVLC:** https://code.videolan.org/JustFox/vlc/-/tree/a0cf299aebd1b232abb420432aa614498487bd51

The binary is built from those exact (immutable) commits. The libVLC commit is upstream libVLC
commit `cecd7211e` (VLCKit `4.0.0-a28`'s pinned `TESTEDHASH`) with the patch series
`libvlc/patches/0001-0011` from the VLCKit commit applied, together with the `VLCMediaPlayer`
teardown fixes in the VLCKit Objective-C layer. Both the iOS and tvOS slices are built from this
same source.

Of those eleven patch files, `0001`-`0009` are upstream VLCKit's own series, carried unchanged. The
two JustFox patches are:

- `0010` `video_output/apple`: fix a use-after-free in the Picture-in-Picture delegate on teardown
- `0011` `contrib/ffmpeg`: keep FFmpeg's MLP decoder, demuxer and parser out of iOS-family builds,
  as earlier releases did (FFmpeg's TrueHD decoder needs the MLP parser, so it stays out too)

The build runs in release mode (`compileAndBuildVLCKit.sh -r`), as upstream's own packaging does
since `4.0.0-a28`: libVLC is configured with `--disable-debug`, which defines `NDEBUG`, so its
internal `assert()`s compile out instead of `abort()`-ing on edge-case streams, and the VLCKit
framework is built in Xcode's Release configuration.

`VLCKit.framework` is a **dynamic** framework, so the library remains replaceable, satisfying the
LGPL relink requirement.

See `LICENSE` for the full license notice.
