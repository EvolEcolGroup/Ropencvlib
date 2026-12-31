#!/bin/bash
# Vendor the parts of OpenCV that Ropencvlib builds into src/opencv:
# the CMake scripts, the core, imgproc, geometry, flann and imgcodecs modules
# (without their tests, benchmarks, docs and bindings), the IPP hal and its
# download script, the ARM carotene hal, and the bundled zlib, dlpack and
# image codecs (libpng, libjpeg-turbo, libtiff, libwebp).
# Usage: tools/vendor_opencv.sh <version> <sha256 of the GitHub tarball>
set -euo pipefail
ver=${1:-5.1.0}
sha=${2:-638c1dae7e37e45afea21aa217dc667ad7cf57acc66cdf652c074f1e0e5ad6d2}
pkg=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -sSL -o "$tmp/opencv.tar.gz" \
  "https://github.com/opencv/opencv/archive/refs/tags/${ver}.tar.gz"
echo "${sha}  $tmp/opencv.tar.gz" | sha256sum -c -
tar -xzf "$tmp/opencv.tar.gz" -C "$tmp"
src="$tmp/opencv-${ver}"
out="$pkg/src/opencv"
rm -rf "$out"
mkdir -p "$out/doc" "$out/docs_sphinx" "$out/hal" "$out/3rdparty" "$out/modules"
cd "$src"
cp -r CMakeLists.txt LICENSE COPYRIGHT cmake include "$out/"
# platform files the CMake scripts read (Info.plist templates on macOS,
# valgrind suppressions, Linux toolchains); not the Android, Windows or
# JavaScript packaging
mkdir -p "$out/platforms"
cp -r platforms/osx platforms/ios platforms/scripts platforms/linux \
  platforms/readme.txt "$out/platforms/"
# the build adds these folders whatever the options: keep their CMake files
cp doc/CMakeLists.txt "$out/doc/"
cp docs_sphinx/CMakeLists.txt "$out/docs_sphinx/"
cp -r hal/ipp hal/carotene "$out/hal/"
cp -r 3rdparty/zlib 3rdparty/ippicv 3rdparty/include 3rdparty/dlpack \
  3rdparty/libpng 3rdparty/libjpeg-turbo 3rdparty/libtiff 3rdparty/libwebp \
  3rdparty/readme.txt "$out/3rdparty/"
for m in core imgproc geometry flann imgcodecs; do
  mkdir -p "$out/modules/$m"
  (cd "modules/$m" && tar -cf - --exclude=./test --exclude=./perf \
    --exclude=./doc --exclude=./misc --exclude=./samples .) |
    tar -xf - -C "$out/modules/$m"
done
echo "$ver" > "$out/VERSION_VENDORED"
du -sh "$out"
