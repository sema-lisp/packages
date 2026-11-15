# Changelog

## 0.1.1 — 2026-11-15

### Fixed

- README: the `sema-dotenv` link pointed at a
  `github.com/sema-lisp/sema-dotenv` repository that does not exist. It now
  points at the registry page, `pkg.sema-lang.com/packages/sema-dotenv`.

## 0.1.0 — 2026-07-07

### Added

- Initial release: `config/read`, `config/load`, `config/env-overrides`,
  `config/get`, `config/get-in`, `config/require!`.
- File formats: `.sema` (Sema map literal), `.toml`, `.json`.
- Expansion directives: `${VAR}` / `${VAR:default}` string interpolation,
  `:%env` with `:default` and `:as` coercions, `:%ref` with cycle detection,
  `:%or`, and `:%profiles` profile sections.
