test_that("the shipped OpenCV is 5.1.0, and IPP is on only on x86-64", {
  expect_identical(opencv_version(), "5.1.0")
  expect_type(ipp_enabled(), "logical")
  if (!grepl("x86_64|amd64", R.version$arch, ignore.case = TRUE)) {
    expect_false(ipp_enabled())
  }
  info <- utils::capture.output(build_information())
  expect_true(any(grepl("imgproc", info)))
  expect_true(any(grepl("imgcodecs", info)))
})

test_that("the flags point to the installed headers and libraries", {
  utils::capture.output(inc <- cflags())
  inc_dir <- gsub("^-I[\"']|[\"']$", "", inc)
  # shQuote() quotes with ' on Unix and " on Windows
  expect_true(file.exists(file.path(inc_dir, "opencv2", "imgproc.hpp")))
  expect_true(file.exists(file.path(inc_dir, "opencv2", "imgcodecs.hpp")))
  utils::capture.output(lib <- libs())
  paths <- regmatches(lib, gregexpr("[\"'][^\"']+[\"']", lib))[[1]]
  # Five OpenCV libraries, four bundled codecs and zlib, plus three IPP
  # libraries when built
  expect_length(paths, 10L + 3L * ipp_enabled())
  expect_true(all(file.exists(gsub("[\"']", "", paths))))
})

test_that("C++ code compiles and links against the flags", {
  skip_on_cran()
  skip_if_not_installed("Rcpp")
  utils::capture.output(inc <- cflags(), lib <- libs())
  old <- Sys.getenv(c("PKG_CPPFLAGS", "PKG_LIBS"))
  on.exit(Sys.setenv(PKG_CPPFLAGS = old[[1]], PKG_LIBS = old[[2]]))
  Sys.setenv(PKG_CPPFLAGS = inc, PKG_LIBS = lib)
  Rcpp::sourceCpp(code = "
    #include <Rcpp.h>
    #include <opencv2/imgproc.hpp>
    #include <opencv2/imgcodecs.hpp>
    #include <opencv2/geometry.hpp>
    // [[Rcpp::export]]
    double edge_dist_sum() {
      cv::Mat img = cv::Mat::zeros(64, 64, CV_8U);
      cv::rectangle(img, cv::Rect(16, 16, 32, 32), cv::Scalar(255), -1);
      cv::Mat edges, dist;
      cv::Canny(img, edges, 50, 150);
      cv::distanceTransform(edges == 0, dist, cv::DIST_L2, cv::DIST_MASK_5);
      return cv::sum(dist)[0];
    }
    // [[Rcpp::export]]
    bool codec_roundtrip(std::string path) {
      cv::Mat img(16, 20, CV_8UC3, cv::Scalar(40, 120, 210));
      if (!cv::imwrite(path, img)) return false;
      cv::Mat back = cv::imread(path, cv::IMREAD_COLOR);
      return !back.empty() && back.rows == 16 && back.cols == 20 &&
        back.channels() == 3;
    }")
  expect_gt(edge_dist_sum(), 0)
  for (ext in c(".png", ".jpg", ".tif", ".webp", ".bmp")) {
    path <- tempfile(fileext = ext)
    on.exit(unlink(path), add = TRUE)
    expect_true(codec_roundtrip(path), info = paste("codec:", ext))
  }
})
