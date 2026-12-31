#' Ropencvlib: the OpenCV library for R packages
#'
#' Ropencvlib builds the core, image processing and image codec modules of
#' OpenCV from the source it ships, as static libraries, and gives other
#' packages the flags to compile and link C++ code against them. Add
#' `Ropencvlib` to `Imports` and `GNU make` to `SystemRequirements` in their
#' DESCRIPTION file, and in `src/Makevars`:
#'
#' ```
#' CXX_STD = CXX17
#' PKG_CPPFLAGS = $(shell "$(R_HOME)/bin/Rscript" -e "Ropencvlib::cflags()")
#' PKG_LIBS = $(shell "$(R_HOME)/bin/Rscript" -e "Ropencvlib::libs()")
#' ```
#'
#' @details The OpenCV modules built are `core`, `imgproc` and `imgcodecs`
#'   (with bundled PNG, JPEG, TIFF, WebP, BMP and GIF support), along with
#'   the `flann` and `geometry` modules that `imgproc` needs in OpenCV 5. On
#'   x86-64 Linux and macOS, OpenCV also uses Intel's IPP-ICV, a free prebuilt
#'   library that OpenCV's build downloads and that speeds up many image
#'   functions (the environment variable `ROPENCVLIB_IPP` set to `OFF` at
#'   installation builds without it). Parallel loops use pthreads; call
#'   `cv::setNumThreads()` to set their number.
#'
#'   This software is based in part on the work of the Independent JPEG Group.
#'   See `inst/COPYRIGHTS` and `opencv/licenses/opencv5/` for full third-party
#'   copyright notices and licences.
#' @references Bradski, G. (2000). The OpenCV Library. Dr. Dobb's Journal
#'   of Software Tools. <https://opencv.org>
#' @keywords internal
#' @useDynLib Ropencvlib, .registration = TRUE
"_PACKAGE"

# Path of a file or folder of the OpenCV installed with the package
opencv_path <- function(...) {
  system.file("opencv", ..., package = "Ropencvlib", mustWork = TRUE)
}

#' Compiler flags for code that uses OpenCV
#'
#' The include path of the OpenCV headers installed with Ropencvlib, for
#' `PKG_CPPFLAGS` in the `src/Makevars` of a package that links to it.
#'
#' @details The headers are those of OpenCV 5 (`opencv2/core.hpp`,
#'   `opencv2/imgproc.hpp`, `opencv2/imgcodecs.hpp`, ...). In OpenCV 5 the
#'   distance types (`cv::DIST_L2`, `cv::DIST_MASK_5`) are in
#'   `opencv2/geometry.hpp` (also included by `opencv2/opencv.hpp`).
#' @return The flags, invisibly; they are also printed, so that `Makevars`
#'   can read them with `$(shell ...)`.
#' @export
#' @examples
#' cflags()
cflags <- function() {
  flags <- paste0("-I", shQuote(opencv_path("include", "opencv5")))
  cat(flags)
  invisible(flags)
}

#' Linker flags for code that uses OpenCV
#'
#' The static OpenCV libraries installed with Ropencvlib, in link order,
#' and the system libraries they need, for `PKG_LIBS` in the `src/Makevars`
#' of a package that links to Ropencvlib.
#'
#' @details The libraries are given by their full paths, so that the linker
#'   cannot pick up another OpenCV installed on the system. Only the parts
#'   a package uses end up in its shared object.
#' @inherit cflags return
#' @export
#' @examples
#' libs()
libs <- function() {
  lib_dir <- opencv_path("lib")
  third <- file.path(lib_dir, "opencv5", "3rdparty")
  ocv <- file.path(
    lib_dir,
    paste0(
      "libopencv_",
      c("imgcodecs", "imgproc", "geometry", "flann", "core"),
      ".a"
    )
  )
  # Bundled image codecs (libtiff uses libjpeg-turbo, libwebp and zlib;
  # libpng uses zlib), IPP (only when it was built), then zlib
  extra <- file.path(
    third,
    paste0(
      "lib",
      c(
        "libtiff", "libwebp", "libjpeg-turbo", "libpng",
        "ipphal", "ippiw", "ippicv", "zlib"
      ),
      ".a"
    )
  )
  extra <- extra[file.exists(extra)]
  # System libraries: Windows has no libdl and OpenCV's core needs ole32
  # there (CoCreateGuid); macOS imgcodecs links AppKit. On Linux and Windows
  # (GNU ld), --exclude-libs,ALL keeps static OpenCV, codec and IPP symbols
  # private to the package's shared object so they cannot clash with other
  # packages or system libraries. Windows on arm64 links with lld, which does
  # not have that option (nor needs it: R lists the symbols a DLL exports).
  sys_libs <- if (.Platform$OS.type == "windows") {
    if (identical(R.version[["arch"]], "aarch64")) {
      "-lpthread -lole32"
    } else {
      "-Wl,--exclude-libs,ALL -lpthread -lole32"
    }
  } else if (identical(Sys.info()[["sysname"]], "Darwin")) {
    "-ldl -lpthread -lm -framework AppKit"
  } else if (identical(Sys.info()[["sysname"]], "Linux")) {
    "-Wl,--exclude-libs,ALL -ldl -lpthread -lm"
  } else {
    "-ldl -lpthread -lm"
  }
  flags <- paste(c(shQuote(c(ocv, extra)), sys_libs), collapse = " ")
  cat(flags)
  invisible(flags)
}

#' The OpenCV version shipped with Ropencvlib
#'
#' @return A character string, such as `"5.1.0"`.
#' @export
#' @examples
#' opencv_version()
opencv_version <- function() {
  .Call("ropencvlib_version_", PACKAGE = "Ropencvlib")
}

#' Whether OpenCV uses Intel's IPP
#'
#' @return `TRUE` if this build of OpenCV uses Intel's IPP-ICV (x86-64
#'   only), `FALSE` otherwise.
#' @export
#' @examples
#' ipp_enabled()
ipp_enabled <- function() {
  .Call("ropencvlib_ipp_", PACKAGE = "Ropencvlib")
}

#' How OpenCV was built
#'
#' OpenCV's own summary of its build: compiler and flags, the CPU features
#' used directly and dispatched at run time, the modules, the parallel
#' framework and the third-party libraries.
#'
#' @return A character string, invisibly; it is also printed.
#' @export
#' @examples
#' build_information()
build_information <- function() {
  info <- .Call("ropencvlib_build_information_", PACKAGE = "Ropencvlib")
  cat(info)
  invisible(info)
}
