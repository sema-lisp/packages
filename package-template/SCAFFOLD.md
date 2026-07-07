# Scaffolding & publishing a Sema package

This is the `sema-lisp` package template. It's a small, **runnable** example
package (greeting utilities) plus a `scaffold.sema` script that renames it into
your new package in one sweep — like a `configure` step, but written in Sema.

## 1. Start from the template

On GitHub, click **"Use this template"** → create your repo, then clone it.
(Or `git clone` this repo and delete the `.git` directory.)

## 2. Scaffold

Run `scaffold.sema`, passing your package's short name, description, and author.
Script arguments come after `--`:

```bash
sema scaffold.sema -- <name> "<description>" "<author>" [repo-url]

# example
sema scaffold.sema -- tavily "Tavily web search and content extraction for agents" "Ada Lovelace"
```

This rewrites every file: `sema-example` → `sema-<name>`, the `example/`
function prefix → `<name>/`, and fills in the description, the `LICENSE`
copyright holder, and the `repository` URL (defaults to
`https://github.com/sema-lisp/sema-<name>`; pass a 4th argument to override).

Then drop the template tooling and start writing:

```bash
rm scaffold.sema SCAFFOLD.md
$EDITOR package.sema      # replace the example functions with yours
```

The conventions every package follows — module/export layout, naming, error
style, docstrings, README shape — are in
[STYLE.md](https://github.com/sema-lisp/packages/blob/main/STYLE.md).

## 3. Test

`tests.sema` imports the package and the `sema-test` framework by short name:

```bash
sema pkg add sema-test    # once, so the (import "sema-test") resolves
sema tests.sema           # exits non-zero on failure — CI-ready
```

## 4. Publish

Publishing sends the package to a registry under **your** account — whoever's
token you log in with becomes the owner.

```bash
# Get a token from your account page on the registry (e.g. pkg.sema-lang.com),
# or, as an operator: sema-pkg admin token-create <user>
sema pkg login --token <token>

# Bump the version in sema.toml for each release, then:
sema pkg publish
```

Published versions are immutable — bump `version` in `sema.toml` (and add a
`CHANGELOG.md` entry) for every release. Consumers install with:

```bash
sema pkg add sema-<name>
```

> **First-party packages** (published under the official `sema` account) get an
> "Official" badge automatically — ownership is by the publishing token's user,
> no GitHub link required.
