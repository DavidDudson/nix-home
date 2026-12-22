#!/usr/bin/env bash
# Refresh manifest.zst.json to the latest claude-code release (or $1).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
base="https://downloads.claude.ai/claude-code-releases"
version="${1:-$(curl -fsSL "$base/latest")}"
curl -fsSL "$base/$version/manifest.zst.json" --output manifest.zst.json
