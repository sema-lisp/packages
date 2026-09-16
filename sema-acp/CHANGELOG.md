# Changelog

All notable changes to `sema-acp` are documented here.

## 0.1.0 — 2026-09-16

### Added

- `acp/client` / `acp/command` / `acp/close!` — build a client for an agent
  binary, resolve names on PATH, and stop the agent process. The agent starts
  lazily on the first request; `:env` entries override the inherited
  environment.
- `acp/connect!` — start the agent and run the `initialize` handshake, returning
  the negotiated protocol version, agent capabilities, `agentInfo`, and auth
  methods. Registers the `fs/read_text_file` and `fs/write_text_file` handlers
  when the client advertises those capabilities.
- `acp/authenticate` / `acp/logout` — agent authentication methods.
- Sessions: `acp/new-session`, `acp/load-session`, `acp/resume-session`,
  `acp/list-sessions`, `acp/delete-session`, `acp/set-mode`, `acp/set-model`,
  `acp/set-config-option`.
- `acp/prompt` — send a prompt turn, pump its `session/update` notifications
  into ordered updates, dispatch agent requests, and return
  `{:stop-reason :updates :result}`. `acp/prompt-text` returns just the agent's
  text. `acp/cancel` cancels the session's running turn.
- Subscriptions and waiters: `acp/on-update!` / `acp/off-update!` (every
  incoming notification, including progress-only ones such as
  `elicitation/complete`), `acp/on-request!` / `acp/off-request!` (agent
  requests by method), `acp/wait-update`, `acp/wait-request`, `acp/updates`,
  `acp/clear-updates!`. Responses, agent requests, and session updates are
  separate queues; a request is delivered exactly once, so a later turn cannot
  answer a request an earlier turn already handled.
- Message API: `acp/request` and `acp/notify` for methods the package does not
  wrap (`terminal/*`, `elicitation/create`, extensions), `acp/respond` for any
  agent request, and `acp/pump` to read the agent's output without sending.
- Response constructors: `acp/error`, `acp/read-text-file-response`,
  `acp/write-text-file-response`, `acp/permission-response`.
- Offline test suite driven by `fixtures/fake-agent.sema`, a scripted ACP agent
  run as a real subprocess. Covers framing, routing, one-shot request delivery,
  streaming, permission round trips, file read/write handlers, cancellation,
  timeouts, bad JSON, and shutdown. A live initialize test runs when
  `SEMA_ACP_AGENT` or `gemini` is available.
