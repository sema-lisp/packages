# Changelog

## 0.1.1 — 2026-11-15

### Fixed

- README: the `sema-cdp` link pointed at
  `pkg.sema-lang.com/sema-cdp`, which does not exist. It now points at
  `pkg.sema-lang.com/packages/sema-cdp`.

## 0.1.0 — 2026-08-25

### Added

- `browser/launch`, `browser/connect`, `browser/close!`, `browser/page`,
  `browser/pages` (adopt open tabs), `browser/incognito-page`,
  `browser/version`, `browser/with-page` (function form: always closes the
  browser, also on error).
- Navigation and reading: `page/goto` (waits for load; same-document
  navigations return immediately), `page/back`, `page/forward`, `page/reload`,
  `page/set-content`, `page/url`, `page/title`, `page/html`, `page/eval`,
  `page/text`, `page/texts`, `page/attr`, `page/count`, `page/exists?`.
- Auto-waiting actions with real input events: `page/click` (`:button`,
  `:click-count`, `:modifiers`), `page/dblclick`, `page/hover`, `page/focus`,
  `page/fill`, `page/type` (per-key events), `page/press` (chords like
  `"Control+a"`), `page/select`, `page/check`/`page/uncheck` (idempotent),
  `page/upload`; `page/wait-for` with `:attached`/`:visible`/
  `:hidden`/`:detached`.
- `page/pdf`; emulation: `page/set-viewport!`, `page/set-user-agent!`.
- Cookies (`page/cookies`, `page/set-cookie!`, `page/clear-cookies!`), dialog
  auto-answering (`page/on-dialog!`), and network recording
  (`page/track-network!`, `page/requests`, `page/wait-for-response`,
  `page/response-body` — retries while a response is still streaming).
- Iframes as first-class action targets: `page/frame` returns a frame handle
  usable everywhere a page is (selectors, actions, snapshots, refs), backed by
  auto-recreated isolated worlds and `DOM.getContentQuads` main-viewport click
  coordinates; plus `page/frames` and `page/eval-in-frame`.
- Request interception (Fetch domain): `page/on-request!` with
  continue/abort/fulfill/rewrite decisions, `page/block!` by URL substring,
  `page/authenticate!` for HTTP basic/proxy auth (wrong credentials cancel
  instead of looping), `page/stop-intercept!` (single id or list).
- Synchronization: `page/wait-for-function`; `:wait-until` on
  `page/goto`/`page/reload` (`:load`, `:domcontentloaded`, `:networkidle`).
- Observability: console + uncaught-error capture (`page/track-console!`,
  `page/console`, `page/clear-console!`); downloads (`page/downloads-to!`,
  `page/wait-for-download`).
- Input and geometry: `page/scroll` (wheel), `page/drag` (mouse-based),
  `page/bounding-box`, per-element screenshots (`:selector`).
- `page/add-init-script!`; emulation: `page/set-media!` (color scheme, print,
  reduced motion), `page/set-offline!`, `page/set-geolocation!`,
  `page/set-timezone!`, `page/set-cpu-throttle!`, device presets
  (`page/emulate-device!`, `browser/devices`).
- WebSocket frame recording (`page/websocket-frames`), JS coverage
  (`page/start-js-coverage!`/`page/stop-js-coverage`, approximate byte counts),
  clipboard (`page/clipboard-write!`/`page/clipboard-read`, secure contexts
  only), and screencast to PNG frames
  (`page/start-screencast!`/`page/stop-screencast!`).
- Shared incognito contexts: `browser/new-context!`, `browser/context-page`,
  `browser/dispose-context!`; `page/select` accepts a list of values
  (multi-select) and `{:label "..."}`.
- Selector engine: CSS, `text=` (own-text contains, case-insensitive),
  `xpath=`. CSS and `text=` pierce open shadow roots (nested included);
  closed roots and `xpath=` do not.
- `page/screenshot` — PNG/JPEG/WebP bytes or file, `:full-page` and `:quality`
  options.
- Key events carry `windowsVirtualKeyCode`, so pages reading `event.keyCode`
  see real values; named keys cover Enter/Tab/Escape/Backspace/Delete/Insert/
  Home/End/PageUp/PageDown/Space/F1-F12/arrows; remote objects are released
  after every action.
- Agent-facing `page/snapshot` (compact accessibility tree with `[ref=eNNN]`
  handles) plus `page/click-ref` and `page/fill-ref`.
- Pages double as `sema-cdp` sessions — the full protocol remains reachable
  via `cdp/send`.
