# Ropencvlib: progress

## 2026-12-31 (laptopX1gen14): on R-universe, and Windows arm64 fixed (0.0.0.9003)

- **Done:** added to the registry (`EvolEcolGroup/EvolEcolGroup.r-universe.dev`,
  `d268ccc`), built from `main`. 0.0.0.9002 failed on Windows arm64, whose linker
  (lld) has no `--exclude-libs`: the flag is left out there, and CI now has a
  `windows-11-arm` job.
- **Where:** PR #1, merged into `main` (`b582bbd`); `dev` moved to the same commit.
- **Result:** 0.0.0.9003 is published for Linux, macOS and Windows, x86-64 and
  arm64; only WebAssembly fails.
- **Users:** digipoints PR #24 takes it from R-universe (open).
- **Decisions:** WebAssembly left for now.
- **Notes changed:** `design.md`; `summary.md`, `handover.md` and this log are new.
