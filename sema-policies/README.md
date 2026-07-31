# sema-policies

Reusable least-privilege, content-safety, output, and workflow-evidence policies.

These policies are deterministic runtime controls, not legal or regulatory
certifications. Content profiles cover Sema's documented detectors; they do not
classify arbitrary sensitive information.

Version 0.1 intentionally excludes approval workflows, model rerouting,
domain-specific semantic classifiers, and the third-party HeartFlow rule set.
Those controls need dedicated runtime support or licensed rule definitions;
generic literal and regex output rules are available through
`policies/output-contract`.

## Install

```bash
sema pkg add sema-policies
```

Requires Sema 1.34.0 or newer.

## Quick start

```sema
(import "sema-policies")

(define project-policy
  (list
    (policies/model-allowlist ["openai/gpt-5"])
    (policies/read-only-repository ["src/**" "Cargo.toml"])
    policies/no-sensitive-data-to-models))

(defworkflow inspect "Inspect a repository"
  {:policy project-policy}
  (phase "Inspect")
  {:status :success})
```

Policy lists compose as an intersection: every layer must allow an operation,
and the strictest content action wins.

## API

| Function or value | Description |
|---|---|
| `(policies/model-allowlist identities opts?)` | Allow specific `provider/model` identities |
| `(policies/tool-allowlist rules opts?)` | Allow named tools with argument constraints |
| `(policies/read-only-repository paths)` | Allow declared file reads under selected paths |
| `(policies/output-contract contract)` | Enforce LLM-output schema, required fields, limits, patterns, or detectors |
| `policies/no-tools` | Deny every model-requested tool call |
| `policies/no-sensitive-data-to-models` | Block secrets/cards and redact supported personal-data patterns before dispatch |
| `policies/public-content` | Block every supported sensitive-content detector on input and output |
| `policies/public-sector-rag` | Require ownership/source metadata, structured cited LLM output, content controls, and a checkpoint |
| `policies/ai-act-docs-lite` | Require basic ownership/risk/purpose metadata, structured LLM decision records, and a checkpoint |

### `policies/model-allowlist`

```sema
(policies/model-allowlist
  ["openai/gpt-5" "ollama/*"]
  {:on-deny :skip})
```

`identities` is a non-empty list or vector. Exact `provider/model` identities
and the `provider/*` wildcard are supported. `:on-deny :skip` is useful inside
fallback routing; the default is `:fail`.

### `policies/tool-allowlist`

```sema
(policies/tool-allowlist
  {"read-file" {:paths ["src/**" "Cargo.toml"]}
   "fetch-url" {:domains {:allow ["docs.example.com"]
                           :schemes ["https"]
                           :ports [443]}}})
```

Map each allowed tool name to its path, domain, or exact-command constraints.
The default denial becomes a tool-visible error; pass `{:on-deny :fail}` to
abort the run instead.

### `policies/read-only-repository`

```sema
(policies/read-only-repository ["src/**" "crates/**" "Cargo.toml"])
```

This profile evaluates semantic subjects declared by `deftool`, so it is
independent of tool names. It permits matching `:file-read` subjects and denies
file writes/deletes, commands, network requests, external actions, undeclared
subjects, and paths outside the workspace.

### `policies/output-contract`

```sema
(policies/output-contract
  {:schema {:answer {:type :string}
            :sources {:type :list}}
   :require [:answer :sources]
   :max-length 8000
   :forbid [{:id :no-placeholder :contains "TODO"}]})
```

The contract is the core `:output` policy map. Supported field types are
`:string`, `:number`, `:boolean`, and `:list`. Structural checks run on the
terminal LLM response; detector and forbidden-pattern checks also guard agent
rounds and buffered streams. This does not validate the value returned by the
workflow body.

### `policies/no-tools`

```sema
{:policy policies/no-tools}
```

Denies all model-requested tools. It does not remove ordinary Sema capabilities;
use workflow `:permissions` for the outer sandbox ceiling.

### `policies/no-sensitive-data-to-models`

Blocks detected secrets and payment-card numbers before provider dispatch.
Detected email addresses, phone numbers, and IPv4 addresses are replaced with
typed redaction markers. Detectors are deterministic patterns and may have
false positives or false negatives.

### `policies/public-content`

Blocks the supported secret, payment-card, email, phone, and IPv4 detectors on
input and output. The name describes the intended data boundary, not an
automatic proof that otherwise-unmatched content is public.

### `policies/public-sector-rag`

Requires non-empty workflow metadata keys `:owner`, `:data-classification`, and
`:source`; a terminal LLM JSON object with non-empty `answer` and `sources`; the
standard content controls; and at least one checkpoint event. It is a practical
baseline for auditable RAG, not a public-sector compliance certification.

### `policies/ai-act-docs-lite`

Requires non-empty `:owner`, `:risk-tier`, and `:intended-purpose` metadata; a
terminal LLM decision record with `decision`, `rationale`, and `sources`; and
at least one checkpoint. It supports documentation workflows but does not by
itself establish EU AI Act compliance.

## Evidence export

Export a completed workflow's generic evidence bundle with:

```bash
sema workflow export <run-id>
```

The command writes a JSON event ledger, Markdown summary, and SHA-256 manifest
under the run directory by default.

## Testing

```bash
sema pkg add sema-test
sema tests.sema
```

## License

MIT
