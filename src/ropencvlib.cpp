// Ropencvlib's own entry points: the version and build of the OpenCV it
// ships, and whether IPP is in use. They also check that the static
// libraries link into a package's shared object.
#include <string>
#include <opencv2/core.hpp>
#include <opencv2/core/utility.hpp>

#define R_NO_REMAP
#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>

extern "C" {

// The OpenCV version string, e.g. "5.1.0"
SEXP ropencvlib_version_(void) {
  return Rf_mkString(CV_VERSION);
}

// Whether OpenCV uses Intel's IPP-ICV in this build
SEXP ropencvlib_ipp_(void) {
  return Rf_ScalarLogical(cv::ipp::useIPP() ? 1 : 0);
}

// OpenCV's own description of the build (compiler, flags, modules, CPU
// dispatch, third-party libraries)
SEXP ropencvlib_build_information_(void) {
  return Rf_mkString(cv::getBuildInformation().c_str());
}

static const R_CallMethodDef call_methods[] = {
  {"ropencvlib_version_", (DL_FUNC) &ropencvlib_version_, 0},
  {"ropencvlib_ipp_", (DL_FUNC) &ropencvlib_ipp_, 0},
  {"ropencvlib_build_information_", (DL_FUNC) &ropencvlib_build_information_, 0},
  {NULL, NULL, 0}
};

void R_init_Ropencvlib(DllInfo* dll) {
  R_registerRoutines(dll, NULL, call_methods, NULL, NULL);
  R_useDynamicSymbols(dll, FALSE);
}

}
