#!/usr/bin/env bash
# Fetch secrets from 1Password and cache to disk.
# Run once at session start; all terminals load from the cache.

SECRETS_DIR="$HOME/.config/secrets"
SECRETS_FILE="$SECRETS_DIR/secrets.json"

mkdir -p "$SECRETS_DIR"
chmod 700 "$SECRETS_DIR"

WALLHAVEN_API_KEY=$(op read "op://Private/Wallhaven API Key/credential" 2>/dev/null || echo "")

cat > "$SECRETS_FILE" <<EOF
{
  "WALLHAVEN_API_KEY": "$WALLHAVEN_API_KEY"
}
EOF
chmod 600 "$SECRETS_FILE"

# Variety reads its config (and api key) on launch, not from JSON — write a
# plain-text file the variety-theme wrapper can splice into the active profile.
if [ -n "$WALLHAVEN_API_KEY" ]; then
    printf '%s' "$WALLHAVEN_API_KEY" > "$SECRETS_DIR/wallhaven_api_key"
    chmod 600 "$SECRETS_DIR/wallhaven_api_key"
fi

# HMAC secret shared with GitHub's webhooks; obd reads this file. Kept out of
# secrets.json so no shell exports it. A failed read keeps the cached copy.
WEBHOOK_SECRET=$(op read "op://Private/Overbridge Webhook Secret/password" 2>/dev/null || echo "")
if [ -n "$WEBHOOK_SECRET" ]; then
    (umask 077 && printf '%s' "$WEBHOOK_SECRET" >"$SECRETS_DIR/overbridge_webhook_secret")
fi
