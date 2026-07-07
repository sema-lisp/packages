# Sema Package Style Guide

Conventions for first-party packages in the `sema-lisp` org. Every package in
this directory follows them; the `package-template/` directory is a ready-to-copy
skeleton (and the basis for the `sema-lisp/package-template` template repository).

## Layout

```
sema-<name>/
  sema.toml        # manifest: name, version, description, entrypoint, license, repository
  package.sema     # entrypoint — one (module ...) form with explicit exports
  tests.sema       # runnable test suite: `sema tests.sema` (exit 1 on failure)
  examples/        # optional, runnable .sema examples
  README.md        # install, quick start, full API reference
  CHANGELOG.md     # keep-a-changelog style, newest first
  LICENSE          # MIT
```

### `sema.toml`

```toml
[package]
name = "sema-<name>"
version = "0.1.0"
description = "One sentence, no trailing period, starts with a capability not 'A library for'"
entrypoint = "package.sema"
license = "MIT"
repository = "https://github.com/sema-lisp/packages"
```

`repository` is what `sema pkg publish` sends to the registry — always set it.
First-party packages live together in the `sema-lisp/packages` monorepo, so they
share that URL (not a per-package repo). Distribution is registry-first:
`sema pkg add sema-<name>`.

`[deps]` lists only **runtime** dependencies — packages a consumer needs to
*use* this one. A package that stands alone has no `[deps]` at all. Packages are
independent: they know nothing about their siblings except through declared
runtime dependencies.

`sema-test` is **not** a runtime dependency — it's imported only by `tests.sema`,
which is a development artifact, not part of the package's published contract.
So it does not go in `[deps]` (that would drag a test framework into every
consumer's dependency tree). To run a package's tests in a checkout, use the
workspace `test-all.sh`, which links every local package (including `sema-test`)
into the package cache first — see the Tests section.

## Module & naming

- The entrypoint is **one `(module sema-<name> (export ...) ...)` form**. Only the
  public API is exported; helpers stay private. Don't rely on `--`-prefix naming
  for privacy — the export list is the boundary.
- Every public function is **slash-prefixed with the package's short prefix**:
  the package name minus `sema-` (`sema-url` → `url/parse`, `sema-cli` →
  `cli/parse`, `sema-github` → `github/issues`). Imports are flat (no automatic
  namespacing), so the prefix *is* the namespace.
- Predicates end in `?` (`url/absolute?`). Functions that exit, mutate global
  state, or throw-on-invalid end in `!` (`test/run!`, `validate/check!`).
- Every exported function has a docstring: one sentence, imperative, then
  argument/return notes if non-obvious.
- Comments and docs speak at the package's level: the package's behavior,
  arguments, and observable language semantics. Never reference interpreter
  internals (the VM, compiler, upvalues, Rust source paths) or specific sema
  versions — a reader of the package shouldn't need to know how sema is
  implemented.
- Follow stdlib naming (Decision #24 in the Sema repo): slash-namespaced,
  arrow conversions (`x->y`), keyword-keyed maps for structured data.

## Behavior

- **Errors**: raise with `(error (format ...))`, message pattern
  `"<prefix>: <what went wrong> — <how to fix>"`. Never silently return `nil`
  for a caller mistake; reserve `nil` for "absent" in lookups that document it.
- **Options**: trailing optional map argument (`(thing/do x {:timeout 5000})`),
  keyword keys, documented defaults.
- **Data in, data out**: prefer plain maps/lists/strings over opaque handles.
  When a package has stateful config (e.g. an API client), it's a plain map
  built by a `<prefix>/client` constructor and passed as the first argument.

## API client packages (`sema-github`, `sema-asana`, ...)

- `(<p>/client)` / `(<p>/client {:token "..."})` — builds a client map; token
  falls back to the conventional env var (`GITHUB_TOKEN`, `ASANA_TOKEN`, ...),
  and the constructor errors with the env var name if none is found.
- Every API call takes the client first: `(github/issues client "owner/repo")`.
- Responses are JSON-decoded into keyword-keyed maps; non-2xx statuses raise an
  error containing the method, path, status, and the API's error message.
- Pagination: `<p>/paginate`-style helpers or an `:all-pages` option; never make
  callers hand-roll Link-header parsing.
- Include a raw escape hatch `(<p>/request client method path opts)` so users
  can reach endpoints the wrapper doesn't cover yet.
- Never log or echo tokens; docs use `(env "GITHUB_TOKEN")`, not literals.

## Tests

- `tests.sema` imports the package under test relatively and the framework by
  short name:

  ```sema
  (import "./package.sema")
  (import "sema-test")
  ```

- Tests are `deftest`-style named functions passed to `(test/run! ...)`, which
  prints results and exits 1 on failure — CI-ready via `sema tests.sema`.
- Running the tests is a development-checkout concern, not a consumer one:
  `./test-all.sh` links every local package (including `sema-test`) into
  `~/.sema/packages/` so the short-name imports resolve, then runs all suites.
  Outside the workspace, `sema pkg add sema-test` once makes `sema tests.sema`
  work in a bare clone.
- Network-dependent tests (API clients) must be skippable: guard live calls on
  the relevant env var being present, and always test the pure parts (URL
  building, response shaping, error mapping) offline.

## README

Sections, in order:

1. `# sema-<name>` + one-line description (same as manifest).
2. **Install** — registry form only: `sema pkg add sema-<name>`. (Packages ship
   through the registry, not per-package git repos — they share the monorepo.)
3. **Quick start** — one small, runnable example with expected output in comments.
4. **API** — a summary table (`| Function | Description |`), then a `###`
   subsection per function with signature, argument descriptions, and an example.
5. Package-specific sections as needed (auth setup for API clients, etc.).
6. **Testing** — how to run `tests.sema`.
7. **License** — MIT.

Code fences use ```` ```sema ```` . Examples must actually run — they are checked
during review, not decorative.

## Versioning & changelog

- Semver. Pre-1.0, breaking changes bump the minor version and get a CHANGELOG
  entry explaining the migration.
- `CHANGELOG.md` follows keep-a-changelog headings (`## 0.1.0 — 2026-07-07`,
  `### Added/Changed/Fixed`), newest first.
