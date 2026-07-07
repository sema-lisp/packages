#!/usr/bin/env bash
# Run every package's test suite.
#
# Short-name imports like (import "sema-test") resolve via ~/.sema/packages/,
# and the resolver rejects symlinks — so we copy each local package in first,
# then run each package's tests.sema.
set -uo pipefail
cd "$(dirname "$0")"

PKG_CACHE="$HOME/.sema/packages"
mkdir -p "$PKG_CACHE"

# Sync local packages into the cache (registry-install shape: files, no VCS dirs)
for dir in sema-*/ package-template/; do
  [ -f "$dir/sema.toml" ] || continue
  name=$(sed -n 's/^name = "\(.*\)"/\1/p' "$dir/sema.toml" | head -1)
  [ -n "$name" ] || continue
  rm -rf "${PKG_CACHE:?}/$name"
  mkdir -p "$PKG_CACHE/$name"
  find "$dir" -maxdepth 1 -type f -exec cp {} "$PKG_CACHE/$name/" \;
done

failed=0
ran=0
for dir in sema-*/ package-template/; do
  [ -f "$dir/tests.sema" ] || continue
  ran=$((ran + 1))
  echo "── ${dir%/}"
  if ! (cd "$dir" && sema tests.sema); then
    failed=$((failed + 1))
    echo "   FAILED: ${dir%/}"
  fi
done

echo
if [ "$failed" -gt 0 ]; then
  echo "✗ $failed of $ran package suites failed"
  exit 1
fi
echo "✓ all $ran package suites passed"
