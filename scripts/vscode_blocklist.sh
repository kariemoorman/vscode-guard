#!/bin/bash
# /usr/local/bin/vscode_blocklist.sh
# Automatically remove blocklisted VS Code and VSCodium extensions

# ======= Configuration =======

CONFIG_FILE="/etc/vscode_blocker.conf"
source "$CONFIG_FILE"

# =============================
# Detect existing VS Code / VSCodium extension directories
EXT_DIRS=()
[[ -d "/Users/$USER_NAME/.vscode/extensions" ]] && EXT_DIRS+=("/Users/$USER_NAME/.vscode/extensions")
[[ -d "/Users/$USER_NAME/.vscode-oss/extensions" ]] && EXT_DIRS+=("/Users/$USER_NAME/.vscode-oss/extensions")

# Send alert
send_alert() {
    local MESSAGE="$1"
    # Log to file
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $MESSAGE" >> "$LOG_FILE"

    # # Email admin if configured
    # if command -v mail >/dev/null 2>&1 && [ -n "$ADMIN_EMAIL" ]; then
    #     echo "$MESSAGE" | mail -s "VS Code Extension Blocked on $(hostname)" "$ADMIN_EMAIL"
    # fi
}

# Ensure there is at least one directory to scan
if [ ${#EXT_DIRS[@]} -eq 0 ]; then
    send_alert "No VS Code or VSCodium extensions directories found for user $USER_NAME."
    exit 0
fi

# Scan each detected extension directory
for EXT_DIR in "${EXT_DIRS[@]}"; do
    [ -d "$EXT_DIR" ] || continue
    EXT_JSON="$EXT_DIR/extensions.json"

    for ext in "${BLOCKLIST[@]}"; do
        # Remove from extensions.json by identifier.id
        if [ -f "$EXT_JSON" ] && command -v jq >/dev/null 2>&1; then
            TMP_JSON=$(mktemp)
            jq --arg id "$ext" '[.[] | select(.identifier.id != $id)]' "$EXT_JSON" > "$TMP_JSON" && mv "$TMP_JSON" "$EXT_JSON"
            chmod 644 "$EXT_JSON"
        fi
        # Block all matching extension folders
        for extpath in "$EXT_DIR"/${ext}-*; do
            [ -d "$extpath" ] || continue
            chmod 000 "$extpath"
            send_alert "Removed $ext from extensions.json"
            send_alert "Blocked extension folder: $(basename "$extpath")"
        done
    done
done
