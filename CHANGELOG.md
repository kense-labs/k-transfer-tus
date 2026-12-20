# Changelog

All notable changes to `k-transfer-tus` follow [SemVer 2.0.0](https://semver.org/) and the K ecosystem versioning policy.

## [0.1.0] - 2026-12-20

### Added
- Pure-K implementation of `transfer_tus` (可续传协议) on K `>=0.8.5`.
- Clean modular layout (`transfer_tus.k` facade + `internal/` core).
- End-to-end test (`tests/e2e.k`), finite-domain oracle (`verification/model.k`), dual-bound TLC 1.7.4 verification, and mutation counterexample.
- Declarative `k.kcl` + `k.lock` package manifest with `tasks` and SemVer tag `v0.1.0`.
