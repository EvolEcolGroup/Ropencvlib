# Ropencvlib

Ropencvlib builds the core, image processing and image codec modules
(`core`, `imgproc`, `imgcodecs`, with `flann`, `geometry`, and bundled PNG,
JPEG, TIFF and WebP codecs) of [OpenCV](https://opencv.org) (5.1.0) from the
source it ships, as static libraries, so that other R packages can use OpenCV
from C++ without a system installation and without Python.

On x86-64, the build also uses Intel's IPP-ICV, a free prebuilt library
that OpenCV downloads and that roughly halves the time of template
matching. Set `ROPENCVLIB_IPP=OFF` before installing to build without it.

Building needs CMake (>= 3.16) and takes a few minutes; set
`ROPENCVLIB_JOBS` (default 4) to change the number of parallel jobs.

## Using it in a package

In `DESCRIPTION`:

```
Imports: Ropencvlib
SystemRequirements: GNU make
```

In `src/Makevars`:

```
CXX_STD = CXX17
PKG_CPPFLAGS = $(shell "$(R_HOME)/bin/Rscript" -e "Ropencvlib::cflags()")
PKG_LIBS = $(shell "$(R_HOME)/bin/Rscript" -e "Ropencvlib::libs()")
```

`opencv_version()`, `ipp_enabled()` and `build_information()` describe the
build.

## Updating OpenCV

`tools/vendor_opencv.sh <version> <sha256>` downloads an OpenCV release
from GitHub, checks its checksum, and copies the parts the package builds
into `src/opencv`.

## Licences and attribution

Ropencvlib is licensed under the Apache License 2.0 (see `LICENSE.md`).
All vendored OpenCV and third-party codec sources are distributed under
permissive open-source licences detailed in `inst/COPYRIGHTS`, with full
licence texts installed under `opencv/licenses/opencv5/`.

This software is based in part on the work of the Independent JPEG Group.

On x86-64 Linux and macOS, OpenCV's build downloads Intel IPP-ICV under the
Intel Simplified Software License (not shipped in the source repository;
reproduced in `opencv/licenses/opencv5/ippicv-EULA.txt` when built). Set
`ROPENCVLIB_IPP=OFF` to build purely from open-source code without IPP-ICV.
