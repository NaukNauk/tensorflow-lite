#!/bin/sh
# Repackages Google's TensorFlowLiteC 2.17.0 xcframework as a static-library xcframework and zips it.
# Usage: scripts/package_static_xcframework.sh <output.zip>
set -eu

SRC_URL="https://dl.google.com/tflite-release/ios/prod/tensorflow/lite/release/ios/release/32/20240729-115310/TensorFlowLiteC/2.17.0/0c10b3543e01f547/TensorFlowLiteC-2.17.0.tar.gz"
SRC_SHA256="9667b476015f136e5b332ce040e12822c4ac6d5c58947882ddc809cdff0fb99e"

out=$(cd "$(dirname "${1:?usage: $0 <output.zip>}")" && pwd)/$(basename "$1")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# Keeps archive member timestamps out of the static libraries.
export ZERO_AR_DATE=1

curl -sSfL -o "$work/src.tar.gz" "$SRC_URL"
echo "$SRC_SHA256  $work/src.tar.gz" | shasum -a 256 -c -
tar -xzf "$work/src.tar.gz" -C "$work"
src="$work/TensorFlowLiteC-2.17.0/Frameworks/TensorFlowLiteC.xcframework"

set --
for slice in ios-arm64 ios-arm64_x86_64-simulator; do
  fw="$src/$slice/TensorFlowLiteC.framework"
  dst="$work/$slice"
  mkdir -p "$dst/Headers/TensorFlowLiteC"
  # Google ships one relocatable object per architecture. Each goes into its own archive.
  for arch in $(lipo -archs "$fw/TensorFlowLiteC"); do
    lipo -thin "$arch" "$fw/TensorFlowLiteC" -output "$dst/$arch.o"
    libtool -static -o "$dst/$arch.a" "$dst/$arch.o"
  done
  lipo -create "$dst"/*.a -output "$dst/libTensorFlowLiteC.a"
  # Xcode merges the headers of every library xcframework into one include directory, so the headers
  # and module map stay under TensorFlowLiteC/. The umbrella header already imports <TensorFlowLiteC/...>.
  cp "$fw"/Headers/*.h "$dst/Headers/TensorFlowLiteC/"
  sed 's/^framework module /module /' "$fw/Modules/module.modulemap" > "$dst/Headers/TensorFlowLiteC/module.modulemap"
  set -- "$@" -library "$dst/libTensorFlowLiteC.a" -headers "$dst/Headers"
done

mkdir "$work/out"
xcodebuild -create-xcframework "$@" -output "$work/out/TensorFlowLiteC.xcframework"
rm -f "$out"
(cd "$work/out" && zip -qry "$out" TensorFlowLiteC.xcframework)
swift package compute-checksum "$out"
