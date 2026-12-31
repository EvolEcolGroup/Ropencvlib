# Ropencvlib (development version)

* fix the installation on Windows arm64, whose linker has no `--exclude-libs`
* adds the `imgcodecs` module with bundled PNG (`libpng`), JPEG
  (`libjpeg-turbo`), TIFF (`libtiff`) and WebP (`libwebp`) codecs (plus
  built-in BMP and GIF), so downstream packages can call `cv::imread()`
  directly; `libs()` now includes `libopencv_imgcodecs.a`, the bundled codec
  archives in link order, `-framework AppKit` on macOS, and
  `-Wl,--exclude-libs,ALL` on Linux and Windows
* builds and passes its checks on Linux, macOS (arm64) and Windows: the build
  script is in `tools/`, the carotene HAL is off, and `libs()` gives the
  system libraries each platform needs
