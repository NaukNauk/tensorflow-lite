# TensorFlowLiteC 2.17.0 for SwiftPM

Google's `TensorFlowLiteC` 2.17.0 xcframework, packaged for a SwiftPM `binaryTarget`, for `nauknauk_mobile`. Google
publishes TensorFlow Lite for iOS only as CocoaPods archives.

The `2.17.0` release holds `TensorFlowLiteC.xcframework.zip`. Its SwiftPM checksum is
`bcfcf57f954408f43b012d4c303645452076673e3fe12a04d9ba75b357f369cf`.

## Contents

The xcframework is `Frameworks/TensorFlowLiteC.xcframework` from the official archive, byte for byte, plus one file in
each framework slice:

- **Source.** The `TensorFlowLiteC` 2.17.0 podspec on CocoaPods trunk downloads
  `https://dl.google.com/tflite-release/ios/prod/tensorflow/lite/release/ios/release/32/20240729-115310/TensorFlowLiteC/2.17.0/0c10b3543e01f547/TensorFlowLiteC-2.17.0.tar.gz`.
- **Added `Info.plist`.** `ios-arm64/TensorFlowLiteC.framework/Info.plist` and
  `ios-arm64_x86_64-simulator/TensorFlowLiteC.framework/Info.plist`. Xcode embeds a static framework from SwiftPM as a
  stub that carries `PrivacyInfo.xcprivacy`, and without an `Info.plist` its validation fails with "did not contain an
  Info.plist". The keys follow Firebase's static frameworks, including `MinimumOSVersion` `100.0`.

The TensorFlowLiteCCoreML and TensorFlowLiteCMetal frameworks from the same archive are not included.

## Static library release

The `2.17.0-static.1` release holds a `TensorFlowLiteC.xcframework.zip` with static libraries instead of frameworks. Its
SwiftPM checksum is `d61a5d9e0736bb40969a79e81ebc0b992573cfffb7908d7ee4edd81e42d69eda`.

- **Why.** Xcode embeds a framework from a SwiftPM binary target even when it is static, and injects a stub binary into
  it. App Store Connect then validates that framework's `Info.plist`, including `MinimumOSVersion`. A library
  xcframework has no framework, so nothing is embedded and there is no plist to keep in step with the app.
- **Libraries.** Each slice's archive holds Google's object file for that architecture byte for byte, plus the
  archive format's alignment padding.
- **Headers.** The headers and module map sit under `Headers/TensorFlowLiteC/`. Xcode copies the headers of every
  library xcframework into one directory, and the umbrella header imports `<TensorFlowLiteC/...>`. The module map is
  Google's, declared as a plain module instead of a framework module.
- **Privacy manifest.** The archive has none. The consuming package ships the official `PrivacyInfo.xcprivacy` in a
  resource bundle.

`scripts/package_static_xcframework.sh <output.zip>` rebuilds the archive. It downloads the official archive, checks its
SHA-256 and prints the SwiftPM checksum of the ZIP. Consumers pin the checksum of the published asset.

## License

TensorFlow is licensed under the Apache License 2.0. `LICENSE` is TensorFlow's `LICENSE` at `v2.17.0`.
