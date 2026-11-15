# Changelog

## 0.1.1 — 2026-11-15

### Fixed

- README: the `sema-browser` link pointed at
  `pkg.sema-lang.com/sema-browser`, which does not exist. It now points at
  `pkg.sema-lang.com/packages/sema-browser`.

## 0.1.0 — 2026-08-25

### Added

- `cdp/launch` — spawn a Chrome-compatible browser with remote debugging
  (headless by default), discovering the binary via `SEMA_CHROME` or
  well-known install paths (`cdp/find-chrome`): Chrome, Chromium, Brave, and
  Edge on macOS, Linux, and Windows (roots from `PROGRAMFILES`,
  `PROGRAMFILES(X86)`, `LOCALAPPDATA`). `cdp/browser-candidates` exposes the
  probed list. Launches with
  `--disable-features=BackForwardCache`: a bfcache-restored page stops acking
  synthetic wheel events in headless, hanging later Input commands.
- `cdp/connect` — attach to a running browser by `ws://` or `http://` address.
- `cdp/send` — commands with per-call timeout; CDP error responses raise.
- Flat-session target handling: `cdp/targets`, `cdp/new-target!`,
  `cdp/attach!`, `cdp/detach!`.
- Event handling on a single-threaded message pump: `cdp/on!`/`cdp/off!`,
  `cdp/pump`, `cdp/wait-event` (checks buffered events first, consumes on
  match), `cdp/events`, `cdp/clear-events!`. Responses are routed by command
  id, so handlers can safely call `cdp/send` themselves.
- `cdp/version` — Browser.getVersion.
- `cdp/close!` — Browser.close, socket close, process kill, and deletion of the
  temp profile dir when cdp/launch created it (a caller-supplied
  :user-data-dir is never touched).
