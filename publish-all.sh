#!/usr/bin/env bash
# Publish every first-party package to the registry.
#
# Log in ONCE as the account that should own the packages (the `sema` house
# account gets the "Official" badge), then run this:
#
#   sema pkg login --token <token>     # token from the account page, or:
#                                      #   sema-pkg admin token-create sema
#   ./publish-all.sh                   # publishes each sema-*/ at its version
#
# Publishing is version-immutable: a version already on the registry is skipped
# (reported, not fatal). Bump `version` in a package's sema.toml to release an
# update, then re-run.
#
# Options:
#   --registry <url>   publish to a specific registry (default: configured one)
#   --dry-run          print what would be published without publishing
set -uo pipefail
cd "$(dirname "$0")"

REGISTRY_ARGS=()
DRY_RUN=0
while [ $# -gt 0 ]; do
  case "$1" in
    --registry) REGISTRY_ARGS=(--registry "$2"); shift 2 ;;
    --dry-run)  DRY_RUN=1; shift ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

published=0 skipped=0 failed=0

for dir in sema-*/; do
  [ -f "$dir/sema.toml" ] || continue
  name=$(sed -n 's/^name = "\(.*\)"/\1/p' "$dir/sema.toml" | head -1)
  version=$(sed -n 's/^version = "\(.*\)"/\1/p' "$dir/sema.toml" | head -1)
  # sema-test is a dev/test framework, not a service integration — publish it too
  # (consumers need it for `sema pkg add sema-test`); nothing is excluded here.
  printf "── %-22s %s  " "$name" "$version"

  if [ "$DRY_RUN" = "1" ]; then
    echo "(dry-run)"
    continue
  fi

  # `${arr[@]+...}` expands to nothing on an empty array (bash 3.2-safe under set -u).
  out=$(cd "$dir" && sema pkg publish ${REGISTRY_ARGS[@]+"${REGISTRY_ARGS[@]}"} 2>&1)
  if [ $? -eq 0 ]; then
    echo "✓ published"
    published=$((published + 1))
  elif echo "$out" | grep -qiE "already exists|already published|version.*exists|conflict"; then
    echo "· already on registry (skipped)"
    skipped=$((skipped + 1))
  else
    echo "✗ FAILED"
    echo "$out" | sed 's/^/    /'
    failed=$((failed + 1))
  fi
done

echo
echo "published=$published  skipped=$skipped  failed=$failed"
[ "$failed" -eq 0 ]
