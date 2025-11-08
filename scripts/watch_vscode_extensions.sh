#!/bin/bash
#/usr/local/bin/
# Watches VS Code & VSCodium extension folders in real time via fswatch

# ======= Configuration =======

CONFIG_FILE="/etc/vscode_blocker.conf"
source "$CONFIG_FILE"

# =============================

# Potential extension directories
EXT_DIRS=()
[[ -d "/Users/$USER_NAME/.vscode/extensions" ]] && EXT_DIRS+=("/Users/$USER_NAME/.vscode/extensions")
[[ -d "/Users/$USER_NAME/.vscode-oss/extensions" ]] && EXT_DIRS+=("/Users/$USER_NAME/.vscode-oss/extensions")

if [ ${#EXT_DIRS[@]} -eq 0 ]; then
    echo "$(date): No extension directories found for $USER_NAME" >> "$LOG_FILE"
    exit 0
fi

# Combine all directories into one fswatch command
echo "$(date): Starting real-time monitor for ${EXT_DIRS[*]}" >> "$LOG_FILE"

/usr/local/bin/fswatch -0 "${EXT_DIRS[@]}" | while read -d "" event; do
    echo "$(date): Change detected in $event — running block script" >> "$LOG_FILE"
    "$BLOCK_SCRIPT"
done
