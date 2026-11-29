# Case-insensitive, partial-word completion matching.
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# Export secrets from the cached secrets.json, if present.
secrets_file="$HOME/.config/secrets/secrets.json"
if [[ -r $secrets_file ]] && command -v jq >/dev/null; then
  eval "$(jq -r 'to_entries[]
    | select(.key | test("^[A-Za-z_][A-Za-z0-9_]*$"))
    | select(.value | type == "string")
    | "export \(.key)=\(.value | @sh)"' "$secrets_file")"
fi
unset secrets_file
