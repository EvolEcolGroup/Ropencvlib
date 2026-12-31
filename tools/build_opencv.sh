#!/bin/sh
# Build the vendored OpenCV (src/opencv) with CMake into src/opencv-install,
# as static, position-independent libraries. Called by src/Makevars, from
# src/. Builds core, imgproc and imgcodecs (with bundled PNG, JPEG, TIFF and
# WebP codecs); all other codecs are switched off so CMake never picks up
# system codec libraries or unvendored copies.
#
# Environment variables:
#   CMAKE            the cmake program (default: cmake on the PATH)
#   ROPENCVLIB_JOBS  parallel build jobs (default 4)
#   ROPENCVLIB_IPP   ON, OFF or auto (default): Intel's IPP-ICV, a free
#                    prebuilt library that OpenCV downloads and uses to speed
#                    up many image functions; auto turns it on on x86-64 only.
#                    If the download fails, the build goes on without it.
set -e
cmake_bin=${CMAKE:-cmake}
if ! command -v "$cmake_bin" > /dev/null 2>&1; then
  echo "Ropencvlib needs CMake (>= 3.16) to build OpenCV: install cmake," \
    "or set CMAKE to its path." >&2
  exit 1
fi
jobs=${ROPENCVLIB_JOBS:-4}
ipp=${ROPENCVLIB_IPP:-auto}
case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*) windows=yes ;;
  *) windows=no ;;
esac
if [ "$ipp" = "auto" ]; then
  # IPP-ICV has no build for MinGW (Rtools)
  case "$windows-$(uname -m)" in
    no-x86_64 | no-amd64 | no-AMD64) ipp=ON ;;
    *) ipp=OFF ;;
  esac
fi
# R exports its own compiler flags (with -g, and -O2) to make: drop them, so
# that OpenCV builds with its own Release flags (-O3, no debug information,
# which would make the static libraries several times larger)
unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS
here=$(pwd)
build="$here/opencv-build"
# Ninja if there is one; on Windows, Makefiles for Rtools' make (CMake
# would otherwise pick Visual Studio)
if command -v ninja > /dev/null 2>&1; then
  generator="Ninja"
elif [ "$windows" = "yes" ]; then
  generator="MSYS Makefiles"
else
  generator=""
fi

configure() {
  # $1: ON or OFF for IPP; the generator goes in the positional arguments
  ipp_switch=$1
  if [ -n "$generator" ]; then
    set -- -G "$generator"
  else
    set --
  fi
  # MinGW's strict C++17 does not define M_PI (used by geometry)
  if [ "$windows" = "yes" ]; then
    set -- "$@" -DCMAKE_CXX_FLAGS=-D_USE_MATH_DEFINES
  fi
  # core, imgproc (OpenCV 5's imgproc also builds flann and geometry) and
  # imgcodecs (with bundled PNG, JPEG, TIFF and WebP; hardware/ASM codec
  # backends off so builds never need NASM/YASM or platform assemblers); no
  # GUI, video, OpenCL, TBB or OpenMP: parallel loops use pthreads.
  # The install layout is set, so that it is the same on every platform
  # (lib, not lib64 or x64/mingw/staticlib; no version in Windows names)
  "$cmake_bin" "$@" -S "$here/opencv" -B "$build" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$here/opencv-install" \
    -DOPENCV_LIB_INSTALL_PATH=lib -DOPENCV_LIB_ARCHIVE_INSTALL_PATH=lib \
    -DOPENCV_3P_LIB_INSTALL_PATH=lib/opencv5/3rdparty \
    -DOPENCV_INCLUDE_INSTALL_PATH=include/opencv5 \
    -DOPENCV_LICENSES_INSTALL_PATH=share/licenses/opencv5 \
    -DOPENCV_DLLVERSION= -DOPENCV_DEBUG_POSTFIX= \
    -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DBUILD_LIST=core,imgproc,imgcodecs \
    -DBUILD_TESTS=OFF -DBUILD_PERF_TESTS=OFF -DBUILD_EXAMPLES=OFF \
    -DBUILD_DOCS=OFF -DBUILD_opencv_apps=OFF -DBUILD_opencv_python3=OFF \
    -DBUILD_JAVA=OFF -DBUILD_opencv_js=OFF -DBUILD_ANDROID_PROJECTS=OFF \
    -DWITH_IPP="$ipp_switch" -DWITH_HARFBUZZ=OFF -DWITH_KLEIDICV=OFF -DWITH_CAROTENE=OFF \
    -DWITH_FASTCV=OFF -DWITH_NDSRVP=OFF -DWITH_OPENCL=OFF -DWITH_CUDA=OFF \
    -DWITH_EIGEN=OFF -DWITH_LAPACK=OFF -DWITH_ITT=OFF -DWITH_PROTOBUF=OFF \
    -DWITH_OPENEXR=OFF -DWITH_TBB=OFF -DWITH_OPENMP=OFF -DWITH_VA=OFF \
    -DWITH_GTK=OFF -DWITH_QT=OFF -DWITH_FFMPEG=OFF -DWITH_GSTREAMER=OFF \
    -DWITH_V4L=OFF -DWITH_1394=OFF -DWITH_FLATBUFFERS=OFF \
    -DWITH_JPEG=ON -DBUILD_JPEG=ON -DENABLE_LIBJPEG_TURBO_SIMD=OFF \
    -DWITH_PNG=ON -DBUILD_PNG=ON -DPNG_HARDWARE_OPTIMIZATIONS=OFF -DWITH_SPNG=OFF \
    -DWITH_TIFF=ON -DBUILD_TIFF=ON \
    -DWITH_WEBP=ON -DBUILD_WEBP=ON \
    -DWITH_OPENJPEG=OFF -DWITH_JASPER=OFF -DWITH_AVIF=OFF \
    -DWITH_JPEGXL=OFF -DWITH_IMGCODEC_HDR=OFF -DWITH_IMGCODEC_SUNRASTER=OFF \
    -DWITH_IMGCODEC_PXM=OFF -DWITH_IMGCODEC_PFM=OFF -DWITH_GDAL=OFF \
    -DWITH_GDCM=OFF \
    -DBUILD_ZLIB=ON -DOPENCV_GENERATE_PKGCONFIG=ON \
    -DOPENCV_DOWNLOAD_PATH="$build/downloads"
}

if ! configure "$ipp"; then
  if [ "$ipp" = "ON" ]; then
    echo "Ropencvlib: configuring with IPP failed; trying without it." >&2
    rm -rf "$build"
    configure OFF
  else
    exit 1
  fi
fi
"$cmake_bin" --build "$build" -j "$jobs"
"$cmake_bin" --install "$build"
touch "$here/opencv.stamp"
