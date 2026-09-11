# sema-token: Token automation SDK

Status: deferred, not implemented or published.

## Goal

Provide a small Sema wrapper for Token editor's raw automation socket. Keep the
implementation in one `package.sema` module, following `../STYLE.md`. Do not
shell out to Node, `nc`, or the Token CLI to carry requests.

## Prerequisite

The current Sema standard library has WebSocket support (`ws/connect`) but no
public raw Unix-domain socket client. Token's macOS/Linux automation bridge is
newline-delimited JSON over a Unix stream, not WebSocket or HTTP. Add and verify
a general-purpose socket primitive in the Sema language repository first. That
runtime change is separate from this package and needs its own review.

The primitive must support explicit endpoints, bounded connect/read/write,
byte-safe reads, EOF detection, and reliable close on success and error. Decide
the names in Sema's stdlib; do not invent package code against nonexistent APIs.
Windows loopback TCP support can follow, with its limitation documented until
then. No automatic discovery or fallback to another running editor.

## Package API

- `token/client socket-path {:timeout 5000}`: return a plain configuration map;
  require an explicit socket path and a positive finite timeout.
- `token/request! client request`: raw escape hatch returning the full reply.
  Open one connection per request, send one JSON object plus newline, read the
  first complete reply, and always close. Reject malformed JSON, early EOF,
  timeout, oversized replies, and `:ok false` without automatic mutation retries.
- `token/state`, `token/document`, `token/actions`: unwrap their distinct reply
  fields and reject a missing payload rather than return an ambiguous `nil`.
- `token/insert-text!`, `token/set-cursor!`, `token/set-selection!`,
  `token/action!`, `token/scroll!`, `token/set-overlay-input!`, and
  `token/open-paths!`: thin protocol wrappers, with zero-based cursor positions.
- `token/input! client events`: send 1–64 events as one atomic batch. Offer small
  pointer move/button/wheel constructors so target and action share a dispatch.

Keep process launch, fixture ownership, and screenshots outside the first SDK.
Use explicit request deadlines; `open_paths` with `wait: true` waits for documents
to close and needs a caller-selected timeout. Dispatch acknowledgment is not
proof that parsing, saves, or LSP work finished. A timeout does not roll back an
edit or cancel server-side work.

## Implementation and verification

1. Add the socket prerequisite and verify timeout and close behavior.
2. Add `package.sema`, a manifest, README, license, and focused `tests.sema`.
   Use no runtime package dependencies unless the socket API requires one.
3. Exercise a local fake socket: fragmented JSON/UTF-8, response unwrapping,
   server rejection, malformed JSON, EOF, and timeout. Keep generated files under
   a checkout's `target/verification/`, not the system temporary directory.
4. Run against an explicitly launched isolated Token instance: read state and
   document, edit a disposable fixture, and send an atomic pointer batch. Do not
   modify a developer's open editor, config, or documents.
5. Document physical-pixel coordinates, wheel direction, zero-based positions,
   and the distinction between semantic actions and native-handler input. The
   bridge does not simulate OS keyboard events, modifiers, or trackpad momentum.

## Reference

The sibling Token checkout contains the protocol in `src/automation.rs`, the JS
reference wrapper in `scripts/lib/token-automation.mjs`, and its usage guide in
`docs/dev/automation-input.md`. Treat the protocol as the source of truth; share
its behavior without duplicating JS-specific lifecycle machinery.

No manifest is created for this deferred package, so `publish-all.sh` skips it.
Implementation does not authorize registry publication.
