#!/usr/bin/env bash
# Create or update the GitHub webhooks that feed overbridge. Safe to rerun, e.g.
# after rotating the secret. Needs tailscale logged in and fetch-secrets run.
set -euo pipefail

SECRET_FILE="$HOME/.config/secrets/overbridge_webhook_secret"
[ -s "$SECRET_FILE" ] || {
    echo "missing $SECRET_FILE: run fetch-secrets" >&2
    exit 1
}

host=$(tailscale status --json | jq -er '.Self.DNSName | rtrimstr(".") | select(. != "")')
url="https://$host/webhook"

repos=("$@")
[ ${#repos[@]} -gt 0 ] || repos=(nix-home overbridge pioneer analysis)

for repo in "${repos[@]}"; do
    api="repos/DavidDudson/$repo/hooks"
    id=$(gh api "$api" --paginate --jq ".[] | select(.config.url == \"$url\") | .id")
    method=POST
    if [ -n "$id" ]; then
        method=PATCH
        api="$api/$id"
    fi
    # The secret goes through stdin, never argv; the response is discarded.
    jq -n --arg url "$url" --rawfile secret "$SECRET_FILE" '{
        active: true,
        events: ["pull_request", "pull_request_review", "pull_request_review_comment",
                 "issue_comment", "check_suite", "check_run", "push"],
        config: {url: $url, content_type: "json", insecure_ssl: "0",
                 secret: ($secret | rtrimstr("\n"))}
    }' | gh api --method "$method" "$api" --input - >/dev/null
    echo "$repo: $method $url"
done
