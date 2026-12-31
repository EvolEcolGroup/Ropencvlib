# Design of Ropencvlib

Ropencvlib vendors a minimal OpenCV (5.1.0: `core`, `imgproc` and
`imgcodecs`, with `flann`, `geometry`, and bundled PNG, JPEG, TIFF and WebP
codecs) and builds it as static, position-independent libraries at install,
so that downstream R packages can link against OpenCV from C++ while still
compiling in seconds.

## Decisions

- **A companion package** rather than embedding OpenCV in each consumer
  package: OpenCV compiles once (a few minutes) and downstream packages
  install in seconds. Named after Rhtslib and Rhdf5lib.
- **Vendored source** rather than ROpenCVLite (which builds a much larger
  OpenCV + contrib suite via a separate install step and picks its own
  version) or a system OpenCV installation.
- **OpenCV 5.1.0:** pinned release across platforms for consistent behaviour
  with modern Python `cv2` builds.
- **IPP on x86-64 Linux and macOS** (OpenCV's default, matching Python
  wheels): speeds up template matching roughly 2x on a single thread (about
  1.4 s vs 2.8 s for 270 matches in local testing). It is a prebuilt binary
  downloaded at configure time; if the download fails, or if
  `ROPENCVLIB_IPP=OFF` is set, the build continues without it.
- **Bundled image codecs (`imgcodecs`):** provides `cv::imread()` /
  `cv::imwrite()` directly using OpenCV's vendored `libpng`,
  `libjpeg-turbo`, `libtiff` and `libwebp` (with
  `ENABLE_LIBJPEG_TURBO_SIMD=OFF` and `PNG_HARDWARE_OPTIMIZATIONS=OFF` so
  builds need no NASM/YASM or platform assemblers); other codecs remain off
  so CMake never links system codec libraries.

## How it works

- `tools/vendor_opencv.sh` copies the parts built (36 MB, ~6.1 MB source
  tarball): CMake scripts, the five modules without tests, benchmarks,
  docs and bindings, the IPP and carotene hal, zlib, dlpack, and the four
  bundled codec libraries (`libpng`, `libjpeg-turbo`, `libtiff`, `libwebp`).
- `src/Makevars` and `src/Makevars.win` run `tools/build_opencv.sh` (CMake,
  Ninja if found) before compiling `ropencvlib.cpp`, link the static
  libraries into the package's own shared object, and copy headers,
  libraries and licences to `opencv/` in the installed package.
- `cflags()` and `libs()` print the flags for other packages' `Makevars`
  (full paths to the `.a` files in link order, `-framework AppKit` on macOS,
  and `-Wl,--exclude-libs,ALL` on Linux and x86-64 Windows to keep static OpenCV,
  codec and IPP symbols private to each downstream shared object).
