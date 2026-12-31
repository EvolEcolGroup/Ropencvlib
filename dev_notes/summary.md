# Ropencvlib: summary

Updated 2026-12-31 (laptopX1gen14). Ropencvlib has no issue in
dramanica/claude_jobs: no long job is open.

**Status.** Version 0.0.0.9003 is on `main` and `dev`, and on
[R-universe](https://evolecolgroup.r-universe.dev/Ropencvlib) for Linux, macOS
and Windows, on x86-64 and arm64. R-universe marks the run as failed because
WebAssembly does not build. Handover: `dev_notes/handover.md`.

R-universe builds from `main`, so a change reaches users once it is merged
there. digipoints is the first package to use it (its PR #24, open). autogeoref
uses OpenCV from Python only, so it does not depend on Ropencvlib.

**Next steps**
- [ ] **P3** [decide] Build for WebAssembly (webR)? Options: leave it, pass Emscripten's settings to CMake. Recommended: leave it, as no package needs it.
- [ ] **P3** [decide] Submit to CRAN one day? The check warnings of OpenCV's own code would have to go first.
- [ ] **P3** [cleanup] Delete the branch `ci` (0.0.0.9001, from before the history was replaced), if Andrea agrees.
