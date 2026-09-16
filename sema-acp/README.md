# sema-acp

Client for the Agent Client Protocol (ACP): spawn coding agents, open sessions,
stream prompts.

ACP is the JSON-RPC dialect that editors use to drive coding agents — Gemini
CLI, Claude Code, Codex, Cursor, and others. This package is the client side:
it launches the agent as a subprocess, speaks newline-delimited JSON-RPC over
its stdin/stdout, and exposes the protocol's methods as Sema functions.

Agents that speak ACP: [`gemini --acp`](https://github.com/google-gemini/gemini-cli),
[`claude-agent-acp`](https://github.com/agentclientprotocol/claude-agent-acp),
[`codex-acp`](https://github.com/agentclientprotocol/codex-acp). The
[ACP registry](https://agentclientprotocol.com/get-started/registry) lists the
full set.

Implemented from the [ACP v1 specification](https://agentclientprotocol.com).

## Install

```bash
sema pkg add sema-acp
```

The agent itself is a separate program; install it with its own instructions
(`npm i -g @google/gemini-cli`, `npm i -g @zed-industries/claude-code-acp`, ...)
before pointing `acp/client` at it.

## Quick start

```sema
(import "sema-acp")

(define agent (acp/client "gemini" {:args ["--acp"]}))
(define info  (acp/connect! agent))

(println "agent:" (get-in info [:agent-info :name])
         (get-in info [:agent-info :version]))      ; => agent: gemini-cli 0.42.0

(define session (acp/new-session agent "/tmp"))

;; A prompt turn streams session/update notifications and ends with a
;; stop reason. The turn's updates come back in arrival order.
(define turn (acp/prompt agent session "Say hello in three words."))
(println (:stop-reason turn))                       ; => end_turn

(acp/close! agent)
```

`acp/new-session` and `acp/prompt` need the agent to be authenticated (an API
key or a prior login). Run `acp/authenticate` with one of the `:auth-methods`
from `acp/connect!` when it returns any, or let the agent use its own stored
credentials.

To read the agent's answer as plain text:

```sema
(println (acp/prompt-text agent session "Say hello in three words."))
```

## How it works

`acp/client` builds a client map; the agent process starts on the first request
and stays up until `acp/close!`. The client reads the agent's stdout in
complete lines (ACP frames every message on its own line), routes each message,
and buffers anything the caller has not consumed yet:

- **responses** (an `id` plus `result` or `error`) go to the call waiting for
  that id. `acp/request`, `acp/prompt`, and the other request functions read
  while they wait, so responses, `session/update` notifications, and agent
  requests are all handled during a turn.
- **notifications** (a `method`, no `id`) go to the update handlers. The
  `session/update` notification — the one that carries streamed output — is
  additionally buffered for `acp/prompt`, `acp/updates`, and `acp/wait-update`.
- **agent requests** (a `method` plus an `id`) go to the request handlers and
  into the request queue. `session/request_permission`, `fs/read_text_file`,
  and `fs/write_text_file` arrive this way.

Responses, agent requests, and updates are three separate queues. A request is
delivered exactly once: to the matching `:on-request` callback or `acp/wait-request`
whichever consumes it first, never twice, so a later turn cannot answer a
request an earlier turn already handled.

There is no background thread: reading happens inside whichever call is
running. One Sema task should own the client at a time; competing readers would
split the agent's output. Reading is bounded by the buffer caps (200 routed
messages, 1000 updates), which drop the oldest entries first.

## API

| Function | Description |
|---|---|
| `acp/command` | Resolve an agent name to a path, or nil |
| `acp/client` | Build a client for an agent |
| `acp/connect!` | Start the agent and run the initialize handshake |
| `acp/authenticate` | Authenticate with an agent auth method |
| `acp/logout` | End the agent's authenticated state |
| `acp/request` | Send any ACP request, return its result |
| `acp/notify` | Send a JSON-RPC notification |
| `acp/respond` | Answer an agent request |
| `acp/pump` | Read and route the agent's output for a while |
| `acp/new-session` | Create a session, return its id |
| `acp/load-session` | Reopen a session and replay its history |
| `acp/resume-session` | Reconnect to a session without replaying |
| `acp/list-sessions` | List the agent's sessions |
| `acp/delete-session` | Delete a session from history |
| `acp/prompt` | Send a prompt turn, return its updates and stop reason |
| `acp/prompt-text` | Like `acp/prompt`, returning only the agent's text |
| `acp/cancel` | Cancel the session's running turn |
| `acp/set-mode` | Switch the session mode |
| `acp/set-model` | Switch the session model |
| `acp/set-config-option` | Set a session configuration option |
| `acp/on-update!` / `acp/off-update!` | Subscribe to notifications |
| `acp/on-request!` / `acp/off-request!` | Subscribe to agent requests |
| `acp/wait-update` | Wait for one notification |
| `acp/wait-request` | Wait for one agent request |
| `acp/updates` / `acp/clear-updates!` | Inspect or drop buffered updates |
| `acp/error` | Build a JSON-RPC error object |
| `acp/read-text-file-response` | Answer an `fs/read_text_file` request |
| `acp/write-text-file-response` | Answer an `fs/write_text_file` request |
| `acp/permission-response` | Answer a `session/request_permission` request |
| `acp/close!` | Stop the agent and release the buffers |

### `(acp/command agent)` / `(acp/client agent opts)`

`acp/command` resolves a name on `PATH` to its path, or `nil` when it is not
installed — use it to check before creating a client. `acp/client` takes the
agent name or path and an options map:

- `:args` — list of CLI arguments (`{:args ["--acp"]}`)
- `:env` — environment entries for the agent process, applied on top of the
  inherited environment. Leave it out in the usual case; the agent reads its
  own API keys from the inherited environment.
- `:cwd` — working directory for the agent process (default: the system temp dir)
- `:on-update` — notification handler, as in `acp/on-update!`
- `:on-request` — agent request handler, as in `acp/prompt`'s `:on-request`
- `:on-stderr` — handler for each line the agent writes to stderr, as a
  JSON-RPC-shaped error map

### `(acp/connect! client opts)`

Starts the agent and runs `initialize`. Returns:

```sema
{:protocol-version 1
 :capabilities {:loadSession #t
                :promptCapabilities {:image #t :audio #t :embeddedContext #t}
                :mcpCapabilities {:http #t :sse #t}}
 :agent-info {:name "gemini-cli" :title "Gemini CLI" :version "0.42.0"}
 :auth-methods [{:id "oauth-personal" :name "Log in with Google"} ...]
 :result <the raw initialize response>}
```

Options: `:client-info` `{:name :title :version}` (defaults to sema's
identity — agents read the capability flags to decide what they may ask the
client for), `:capabilities` with `:read-text-file`, `:write-text-file`,
`:terminal`, `:form-elicitation`, `:url-elicitation` (all default `#f`), and
`:timeout` ms.

With `:read-text-file` or `:write-text-file` on, the matching `fs/*` handler is
registered and serves the real filesystem: the agent reads and writes files
through the client. Register your own handler for the same method afterwards
(the last one registered wins) to serve unsaved buffers or adds audit logging.

### `(acp/new-session client cwd opts)`

Creates a session and returns the agent's session id. `cwd` becomes the
session's working directory and must be absolute (relative paths resolve
against sema's working directory). Options: `:mcp-servers` (list of MCP server
maps the agent should connect to), `:meta` (sent as `_meta`).

`acp/load-session` reopens a session and replays its conversation through the
update handlers (`:loadSession` capability). `acp/resume-session` reconnects
without replaying (`:sessionCapabilities :resume`). `acp/list-sessions` returns
the agent's sessions and a `:nextCursor` for paging; `acp/delete-session`
removes one.

### `(acp/prompt client session-id prompt opts)`

Sends a prompt turn and waits for it to finish. `prompt` is a string (sent as
one text content block) or a list of content-block maps:

```sema
(acp/prompt agent session
            [{:type "text" :text "What is in this file?"}
             {:type "resource_link" :uri "file:///tmp/notes.md" :name "notes.md"}])
```

Options: `:timeout` ms (default 30000), `:on-update` (called with each
`session/update` notification map as it arrives), `:on-request` (called with
each agent request map), `:session-id`.

Returns `{:stop-reason string :updates list :result map}`. `:updates` holds
this turn's `session/update` notifications in arrival order; each update's
payload is at `[:params :update]` with a `:sessionUpdate` discriminator
(`"agent_message_chunk"`, `"agent_thought_chunk"`, `"tool_call"`,
`"tool_call_update"`, `"plan"`, `"usage_update"`, ...). `:stop-reason` is
`"end_turn"`, `"max_tokens"`, `"max_turn_requests"`, `"refusal"`, or
`"cancelled"`.

Updates stay buffered, so `acp/updates` still sees the turn afterwards.
`acp/wait-update` consumes one update at a time for turn-by-turn loops.

### Streaming a turn

Print chunks as the agent produces them:

```sema
(acp/prompt agent session "Write a haiku about Lisp."
            {:on-update
             (fn (msg)
               (let ((update (get-in msg [:params :update])))
                 (when (= "agent_message_chunk" (:sessionUpdate update))
                   (io/print (get-in update [:content :text])))))})
```

The same hooks work before the turn with `acp/on-update!`, which returns a
handler id for `acp/off-update!`. Handlers see every incoming notification —
`session/update` plus progress-only notifications such as
`elicitation/complete`; a handler registered with `:session-id` sees only that
session's `session/update` notifications.

```sema
(define id (acp/on-update!
             agent
             (fn (msg) (println "update:" (get-in msg [:params :update :sessionUpdate])))
             {:session-id session}))
```

### Permissions and file requests

Agents ask before acting. `session/request_permission` is a normal agent
request: it arrives in `:on-request`, a handler registered with
`acp/on-request!`, or `acp/wait-request`, and gets answered with
`acp/permission-response`:

```sema
(acp/prompt agent session "Refactor that function."
            {:on-request
             (fn (request)
               (when (= (:method request) "session/request_permission")
                 ;; :options is a list of {:optionId :name :kind}; a real UI
                 ;; shows them and returns the chosen one.
                 (acp/permission-response
                   agent request
                   {:option-id (get-in (first (:options (:params request)))
                                [:optionId])})))})
```

`:option-id` picks one of the request's `:options`; `{:cancelled #t}` reports a
cancelled request. Exactly one of the two is required.

For handlers that answer every turn, register once with `acp/on-request!`
instead of passing `:on-request` to each prompt. Registering a method again
replaces the earlier handler, so the client answers each request once:

```sema
(define id (acp/on-request!
             agent "session/request_permission"
             (fn (request) (acp/permission-response agent request {:option-id "allow"}))))

(acp/off-request! agent id)
```

A request is delivered once. `:on-request`, `acp/on-request!` handlers, and
`acp/wait-request` compete for it — whichever consumes it first — and an
unanswered request stays queued rather than being handed to a later turn.

`acp/respond` answers any request that is not covered by a helper, and
`acp/error` builds the error object:

```sema
(acp/respond agent request {:error (acp/error -32602 "path must be absolute")})
```

### `(acp/updates client opts)` / `(acp/wait-update client opts)`

`acp/updates` returns the buffered notifications; `{:clear #t}` drops them
while reading. `acp/wait-update` returns the next one and removes it; options
`:timeout`, `:session-id`, and `:pred` (a predicate on the notification map).

### `(acp/close! client)`

Closes the agent's stdin, waits briefly for it to exit, then kills it if
needed, and clears the client's buffers. Safe to call twice, and safe before
the agent ever started. The client stays usable: the next request starts a
fresh agent process.

## Testing

```bash
sema tests.sema
```

The suite runs a scripted agent (`fixtures/fake-agent.sema`) as a real
subprocess, so framing, routing, permissions, cancellation, and shutdown are
all checked offline. A live test runs too when an agent is available — set
`SEMA_ACP_AGENT` (default: `gemini`), and it is skipped when neither exists.

## License

MIT
