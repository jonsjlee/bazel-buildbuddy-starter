#!/usr/bin/env bash
# Write .buildbuddy.auth.bazelrc with mode 600. Prompts for the key with
# `read -s` (no echo) so it never appears in shell history, process args,
# or an agent's tool transcript. Must be run interactively in your own
# terminal — agents and non-TTY invocations are refused.
#
# Usage: tools/setup/buildbuddy_auth.sh
#
# Re-run any time to rotate; the file is replaced atomically.

set -euo pipefail

if [[ ! -f MODULE.bazel ]]; then
  echo "error: run from the repo root (MODULE.bazel not found in $PWD)" >&2
  exit 1
fi

if [[ ! -t 0 ]]; then
  echo "error: this script must be run interactively in your own terminal" >&2
  exit 1
fi

cat <<'EOF'
Get a personal API key at https://app.buildbuddy.io/settings/personal/api-keys

IMPORTANT: when creating the key, set its scope to CAS-only. Personal
keys must not be able to write to the action cache — only CI is trusted
to populate it. The repo's .bazelrc already sets
--remote_upload_local_results=false for local invocations; the CAS-only
key is the second layer of defense.
EOF

read -r -s -p "Paste the API key: " key
echo

if [[ -z "${key:-}" ]]; then
  echo "error: empty key" >&2
  exit 1
fi

umask 077
tmp="$(mktemp .buildbuddy.auth.bazelrc.tmp.XXXXXX)"
trap 'rm -f "$tmp"' EXIT
printf 'build --remote_header=x-buildbuddy-api-key=%s\n' "$key" > "$tmp"
mv "$tmp" .buildbuddy.auth.bazelrc
chmod 600 .buildbuddy.auth.bazelrc
trap - EXIT

echo "wrote .buildbuddy.auth.bazelrc"
