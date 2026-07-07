# Upstream findings from the package-polish pass (2026-07-07)

Issues in sema 1.28.1 / the stdlib discovered while building these packages.
None block the packages (all worked around), but they're worth fixing in the
mono (`sema/`).

## Runtime bugs

1. **VM panic** — `crates/sema-vm/src/vm.rs:1797` (index out of bounds):
   dispatching a *locally defined* closure appender alongside a second appender
   inside `test/run!` crashes the interpreter. Small repro noted in
   `sema-log/tests.sema` (the second capturing appender is top-level as a
   workaround).
   **FIXED in the mono (2026-07-07, uncommitted as of writing):** root cause
   was `try_run_on_current_vm` comparing the dispatched closure against the
   paused VM's *frame-dynamic* `globals`/`functions` (left stale by
   `run_nested_closure`), spuriously falling back to a fresh VM where
   transitively-called closures dereferenced open upvalues against the wrong
   stack — OOB panic when deep, silent wrong-slot read/write when shallow.
   Fix: root-env ("same interpreter") compatibility + save/restore of
   `globals`/`functions` across nested runs + graceful error instead of panic
   at LOAD/STORE_UPVALUE. Regression tests:
   `test_hof_dispatch_open_upvalue_{deep_nesting_no_panic,shallow_write_back}`
   in `crates/sema/tests/integration_test.rs`. The sema-log workaround stays
   until a release with the fix is installed.
2. **Imports can't shadow builtins in call position** — the bytecode compiler
   emits `CallNative` for known native names (`compiler.rs`; `collect_defines`
   only excludes same-file defines). An imported `log/info` is ignored for
   direct calls `(log/info ...)` — the builtin wins silently; only
   variable-position references see the import. This forced sema-log's API to
   be `log/info!` etc. Arguably a compiler bug.
3. **`(string->number "")` throws** rather than returning nil — made
   `url/parse` crash on `"https://example.com:"` until guarded.
4. **`(< nil 0)` raises** "expected comparable values" — combined with
   `string/index-of` returning nil on no-match, this is an easy crash pattern
   (bit sema-dot-env 0.1.0 on `.env` lines without `=`).

## Stdlib gaps

1. **No `url/encode` / percent-encoding builtin.** sema-url, sema-github, and
   sema-asana each hand-roll an RFC-3986 encoder (UTF-8-byte-correct via
   `string/to-utf8`). A builtin would deduplicate three implementations.
   Note: `char->integer`-based encoders are WRONG for multibyte (encodes
   codepoints, not UTF-8 bytes) — that bug shipped in sema-url 0.1.0-draft.
2. **No `sys/script-args`** — `(sys/args)` includes `("sema" "script.sema" "--"
   ...)`, so every CLI script must slice manually; sema-cli now exports
   `cli/args` for this. A stdlib accessor for "args after --" would help.
3. **No `pr-str`/`repr`** (read-syntax rendering). sema-fmt hand-rolls quoted
   string rendering for its pretty-printer.
4. **No `finally`** in try/catch — save/restore state patterns need a manual
   catch + re-raise (sema-log's `with-context`).
5. **No atoms** — module-level `define` + `set!` or closure dispatch is the
   only mutable-state pattern (fine single-threaded, but undocumented as the
   blessed idiom).
6. **`string/between` miss behavior undocumented** (sema-github guards with
   `string/contains?`).

## Useful facts confirmed (documenting the positive space)

- Package imports are **flat**: the `url/` in `url/parse` is part of the symbol
  name; `(module <name> (export ...) ...)` is the only encapsulation and it
  works (non-exported defines are invisible to importers).
- Short-name imports resolve from `~/.sema/packages/<name>/` with entrypoint
  from `sema.toml`; **symlinked package dirs are rejected** ("package path
  escapes packages directory") — local dev must copy (see `test-all.sh`).
- Map keys iterate **sorted** (BTreeMap) — deterministic query strings, table
  columns, and pp output; packages rely on this.
- `file/append` exists (sema-log appenders are true appends).
- `async/timeout` cancels offloaded I/O, but plain `(sleep ...)` inside a task
  is not preemptable (cooperative scheduler) — documented in sema-retry.
- `(str #t)` is `"#t"` — API clients must map booleans to `"true"/"false"` for
  query strings.
- The docs' claim that package imports get a namespace prefix
  (`website/docs/packages.md`, "Importing Packages" section) does not match
  the implementation (imports are flat) — the docs should be corrected, and
  the selective-import example `(import "pkg" (a b))` errors with
  "import: expected a symbol".
