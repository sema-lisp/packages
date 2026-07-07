# Package Ecosystem Survey — what to port for the Sema registry launch

Researched 2026-07-07 across Clojars (live API download counts), Quicklisp
(monthly stats), MELPA (download snapshot), Racket catalog, and young-language
ecosystems (Gleam/hex.pm, Janet, Fennel). Cross-checked against Sema's actual
stdlib so nothing here duplicates it.

## Key findings

1. **The utility belt is #1 everywhere.** medley (25M Clojars), alexandria
   (Quicklisp #1 for 15 years), dash.el + s.el (MELPA #1/#3), lume (Fennel):
   the most-downloaded thing in every Lisp ecosystem is generic list/map/string
   helpers.
2. **Sema's fat stdlib eliminates ~70% of other ecosystems' top-20.** JSON,
   HTTP client+server, regex, dates, crypto/UUID, CSV, SQLite, TOML, markdown,
   HTML parsing + CSS selectors, diff, archive, git, websockets, KV — all
   top-download categories elsewhere, all already built in. Launch packages
   should be *idiom-defining* (ring contract, SQL-as-data) rather than
   gap-filling.
3. **Young ecosystems build in this order:** test framework → utility belt →
   JSON/HTTP → web framework/router → templating. Sema has 1–3; 4–5 are the gap.
4. **LLM-first re-ranks things:** retry/backoff, caching, cron, and templating
   (prompt templates) rank far above their historical Clojure popularity.

## Top 20 to build (ranked)

> **Correction (2026-07-07):** sema-router and sema-ring are ~fully covered by
> native features and are dropped from the list: the stdlib web-server already
> has `http/router` (path params, wildcards), middleware composition, response
> helpers, static file serving, and SSE streaming; the browser/frontend story is
> `sema-web` (WASM: signals, SIP markup, components, routing) and `llm-proxy`
> (provider proxy for web apps). Remaining server-side gap, if any, is a small
> "extras" package (cookies/sessions/content-negotiation) — verify against the
> web-server docs before building.

| # | Package | What | Modeled on | Difficulty |
|---|---|---|---|---|
| 1 | sema-medley | Utility belt: map-vals, deep-merge, index-by, distinct-by, find-first | medley, alexandria, dash.el | S/M |
| 2 | ~~sema-router~~ | ~~Route matching~~ — **covered by stdlib `http/router`** | compojure, reitit | — |
| 3 | ~~sema-ring~~ | ~~Middleware/handler contract~~ — **covered by stdlib web-server + sema-web** | ring, wisp, circlet | — |
| 4 | sema-log | Leveled structured logging, pluggable appenders | timbre | S |
| 5 | sema-template | {{var}} templating with filters/loops/layouts (also = prompt templates) | selmer, mustache | M |
| 6 | sema-retry | Backoff+jitter, timeouts, circuit breaker, rate limiter | diehard | S |
| 7 | sema-yaml | YAML 1.2 subset parse/emit | clj-yaml | L |
| 8 | sema-strings | Case conversion (camel/snake/kebab), slugify, inflect, pad/wrap/truncate, levenshtein | camel-snake-kebab (21M!), s.el, cuerdas | S |
| 9 | sema-config | Layered config: file+env+profiles, #env/#or/#ref readers | aero, environ | S |
| 10 | sema-jwt | JWT sign/verify via stdlib crypto, claims validation | buddy-sign | M |
| 11 | sema-sql | SQL-as-data query builder targeting stdlib sqlite | honeysql | M |
| 12 | sema-check | Property-based testing: generators, for-all, shrinking; extends sema-test | test.check | M |
| 13 | sema-parse | Parser combinators (instaparse-style grammar layer later) | instaparse, esrap | L |
| 14 | sema-cache | Memoize with TTL/LRU, swappable stores (LLM-call caching) | core.cache | S/M |
| 15 | sema-component | Lifecycle/system wiring: start!/stop!, dependency order | component, mount, integrant | M |
| 16 | sema-http-mock | Stub/record-replay for stdlib http (unblocks API-client testing) | clj-http-fake, VCR | M* |
| 17 | sema-oauth | OAuth2 flows (auth-code+PKCE, client-credentials, refresh) | clj-oauth | M |
| 18 | sema-cron | In-process scheduler, cron expressions | quartzite, chime | M |
| 19 | sema-specter | Declarative nested-data navigation/transform paths | specter | M |
| 20 | sema-semver | SemVer parse/compare/ranges (registry dogfood) | version-clj | S |

\* may need a stdlib hook for http interception.

Honorable mentions: sema-rss (agent workflows), sema-redis (blocked on raw TCP
in stdlib), sema-i18n, sema-fsm, sema-money/decimal; expound-style error
rendering belongs inside sema-validate.

## Raw ecosystem signal (abridged)

- **Clojars all-time:** cheshire 52.7M, potemkin 42.5M, clj-http 40.6M,
  slingshot 40M, ring-core 39.8M, clj-time 39.3M, hiccup 29.3M, schema 26M,
  instaparse 25.5M, medley 25M, camel-snake-kebab 21M, timbre 19.8M,
  compojure 19M, component 18M, environ 17.1M, clj-yaml 12.2M, malli 12M,
  specter 12M, buddy-core 11.7M, aero 10.5M, selmer 9.5M, honeysql 8.4M.
- **Quicklisp:** alexandria, cl-ppcre, split-sequence, iterate, esrap, str,
  serapeum (rest is FFI/threading plumbing Sema doesn't need).
- **MELPA:** dash 4.0M and s 3.1M dominate after excluding editor UI; f (paths)
  2.5M, request 1.1M.
- **Gleam (hex.pm):** gleeunit 534K (test), gleam_json 355K, gleam_http 345K,
  lustre 166K, wisp 154K — test framework and web stack first.
- **Janet:** spork (official utility grab-bag), circlet (ring-like), judge
  (testing), joy (web framework).

Sources: Clojars API (clojars.org/api/artifacts), blog.quicklisp.org stats
posts, phoe/quicklisp-stats, MELPA snapshot gist (CoolHandLouis), Racket pkg
index + discourse, hex.pm, janet.guide, awesome-janet.
