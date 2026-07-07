# Changelog

## 0.1.0 — 2026-07-07

### Added

- Initial release: `config/read`, `config/load`, `config/env-overrides`,
  `config/get`, `config/get-in`, `config/require!`.
- File formats: `.sema` (Sema map literal), `.toml`, `.json`.
- Expansion directives: `${VAR}` / `${VAR:default}` string interpolation,
  `:%env` with `:default` and `:as` coercions, `:%ref` with cycle detection,
  `:%or`, and `:%profiles` profile sections.
