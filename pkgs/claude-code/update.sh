#!/usr/bin/env bash
# Refresh manifest.zst.json to the latest claude-code release (or $1).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
base="https://downloads.claude.ai/claude-code-releases"
version="${1:-$(curl -fsSL "$base/latest")}"
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "bad version: $version" >&2; exit 1; }
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl -fsSL "$base/$version/manifest.zst.json" --output "$tmp"
jq -e --arg v "$version" '.version == $v' "$tmp" >/dev/null
mv "$tmp" manifest.zst.json
