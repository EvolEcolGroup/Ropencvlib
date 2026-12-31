# Ropencvlib: handover

Updated 2026-12-31 (laptopX1gen14). For the next session: read this and
`summary.md` first. History is in `progress.md`; the design is in `design.md`.

## Branches

| branch | purpose | base | pushed | merged |
|---|---|---|---|---|
| `ci` | first version of CI, 0.0.0.9001 | the old history (`7fd2efa`) | yes | no: looks superseded by 0.0.0.9002, whose history starts again at `65e0915` |

## Next tasks

### 1. **P3** [decide] WebAssembly

- **Failure:** CMake stops with "fails to determine the bitness of the target
  platform" (`OpenCVDetectCXXCompiler.cmake`): `tools/build_opencv.sh` calls
  `emcc` without Emscripten's toolchain file.
- **Try:** pass that file with `-DCMAKE_TOOLCHAIN_FILE` when `CC` is `emcc`.
  Not tested; threads may need switching off too.
- **Done when:** the job "R-release for Wasm" passes on R-universe.

### 2. **P3** [decide] CRAN

- Windows x86-64: `std::cout`, `std::cerr` and `abort` in the compiled code
  (warning). Every platform: 4 OpenCL header paths over 100 characters (note).
- Our CI shows more warnings than R-universe, from the vendored source; it
  fails on errors only.

## Backlog

- None.
