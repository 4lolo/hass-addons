#!/usr/bin/env bash
set -euo pipefail

OPTIONS_FILE="/data/options.json"

log() {
    echo "[$(date -Iseconds)] $*"
}

if [ ! -f "$OPTIONS_FILE" ]; then
    log "ERROR: $OPTIONS_FILE not found."
    exit 1
fi

DEVICE_NAME="$(jq -r '.device_name // "home-assistant"' "$OPTIONS_FILE")"
WORKSPACE="$(jq -r '.workspace // "/share/antigravity"' "$OPTIONS_FILE")"
CONFIG_DIR="$(jq -r '(.config_dir // "") | if length > 0 then . else "/config/antigravity" end' "$OPTIONS_FILE")"
GEMINI_API_KEY="$(jq -r '.gemini_api_key // ""' "$OPTIONS_FILE")"
ADC_AUTH="$(jq -r '.adc_auth // false' "$OPTIONS_FILE")"
GOOGLE_CLOUD_LOCATION="$(jq -r '.google_cloud_location // ""' "$OPTIONS_FILE")"
GOOGLE_APPLICATION_CREDENTIALS="$(jq -r '.google_application_credentials // ""' "$OPTIONS_FILE")"
AUTO_UPDATE="$(jq -r '.auto_update // false' "$OPTIONS_FILE")"

export HOME="/data"
export XDG_CONFIG_HOME="/data/.config"
export XDG_CACHE_HOME="/data/.cache"
export PATH="/data/.local/bin:/usr/local/bin:${PATH}"

mkdir -p \
    "$HOME/.gemini/antigravity-cli" \
    "$HOME/.config" \
    "$HOME/.cache" \
    "$HOME/.local/bin" \
    "$WORKSPACE" \
    "$CONFIG_DIR"

# Expose Antigravity's global config directory (~/.gemini/config, including
# mcp_config.json) in Home Assistant's /config directory so it can be edited
# directly from Studio Code Server (VSCode) while keeping auth tokens and
# conversation state private in /data/.gemini/antigravity-cli.
GEMINI_CONFIG_LINK="$HOME/.gemini/config"
TARGET_CANON="$(realpath -m "$CONFIG_DIR")"
LINK_CANON="$(realpath -m "$GEMINI_CONFIG_LINK")"

case "$TARGET_CANON" in
    "$LINK_CANON"/*)
        log "ERROR: config_dir ($CONFIG_DIR) cannot be inside $GEMINI_CONFIG_LINK."
        exit 1
        ;;
esac

if [ "$TARGET_CANON" != "$LINK_CANON" ]; then
    if [ -L "$GEMINI_CONFIG_LINK" ]; then
        ln -sfn "$CONFIG_DIR" "$GEMINI_CONFIG_LINK"
        log "Updated Antigravity config symlink: $GEMINI_CONFIG_LINK -> $CONFIG_DIR"
    elif [ -d "$GEMINI_CONFIG_LINK" ]; then
        log "Migrating existing Antigravity config from $GEMINI_CONFIG_LINK to $CONFIG_DIR..."
        cp -an "$GEMINI_CONFIG_LINK/." "$CONFIG_DIR/"
        rm -rf "$GEMINI_CONFIG_LINK"
        ln -s "$CONFIG_DIR" "$GEMINI_CONFIG_LINK"
        log "Linked Antigravity config: $GEMINI_CONFIG_LINK -> $CONFIG_DIR"
    else
        rm -f "$GEMINI_CONFIG_LINK"
        ln -s "$CONFIG_DIR" "$GEMINI_CONFIG_LINK"
        log "Linked Antigravity config: $GEMINI_CONFIG_LINK -> $CONFIG_DIR"
    fi
fi

# Keep ~/.gemini/config/plugins on the same mount as ~/.gemini/antigravity-cli
# (where marketplace plugins are staged/cached). Separate bind mounts like
# /config and /data trigger EXDEV ("invalid cross-device link") when agy moves
# existing plugin directories aside with rename(2).
CLI_MOUNT="$(findmnt -n -o TARGET --target "$HOME/.gemini/antigravity-cli" 2>/dev/null || true)"
CONFIG_MOUNT="$(findmnt -n -o TARGET --target "$CONFIG_DIR" 2>/dev/null || true)"
if [ -n "$CLI_MOUNT" ] && [ -n "$CONFIG_MOUNT" ] && [ "$CLI_MOUNT" != "$CONFIG_MOUNT" ]; then
    PLUGINS_STORE="$HOME/.gemini/plugins"
    PLUGINS_LINK="$CONFIG_DIR/plugins"
    mkdir -p "$PLUGINS_STORE"
    PLUGINS_STORE_CANON="$(realpath -m "$PLUGINS_STORE")"
    PLUGINS_LINK_CANON="$(realpath -m "$PLUGINS_LINK")"
    if [ "$PLUGINS_STORE_CANON" != "$PLUGINS_LINK_CANON" ]; then
        if [ -L "$PLUGINS_LINK" ]; then
            ln -sfn "$PLUGINS_STORE" "$PLUGINS_LINK"
            log "Updated Antigravity plugins symlink: $PLUGINS_LINK -> $PLUGINS_STORE"
        elif [ -d "$PLUGINS_LINK" ]; then
            log "Migrating existing Antigravity plugins from $PLUGINS_LINK to $PLUGINS_STORE..."
            cp -an "$PLUGINS_LINK/." "$PLUGINS_STORE/"
            rm -rf "$PLUGINS_LINK"
            ln -s "$PLUGINS_STORE" "$PLUGINS_LINK"
            log "Linked Antigravity plugins: $PLUGINS_LINK -> $PLUGINS_STORE"
        elif [ -e "$PLUGINS_LINK" ]; then
            log "WARNING: $PLUGINS_LINK exists and is not a directory or symlink; skipping plugins migration."
        else
            ln -s "$PLUGINS_STORE" "$PLUGINS_LINK"
            log "Linked Antigravity plugins: $PLUGINS_LINK -> $PLUGINS_STORE"
        fi
    fi
fi

MCP_CONFIG_FILE="$CONFIG_DIR/mcp_config.json"
if [ ! -e "$MCP_CONFIG_FILE" ] || [ ! -s "$MCP_CONFIG_FILE" ]; then
    printf '{\n  "mcpServers": {}\n}\n' > "$MCP_CONFIG_FILE"
    log "Initialized starter MCP config at $MCP_CONFIG_FILE"
elif ! jq empty "$MCP_CONFIG_FILE" >/dev/null 2>&1; then
    log "WARNING: $MCP_CONFIG_FILE is not valid JSON. Fix syntax errors and restart the add-on."
fi

if [ "$AUTO_UPDATE" = "true" ]; then
    log "Updating Antigravity CLI..."
    if curl -fsSL https://antigravity.google/cli/install.sh | bash; then
        log "Antigravity CLI updated: $(agy --version || true)"
    else
        log "WARNING: Auto-update failed; continuing with installed binary."
    fi
fi

if [ -n "$GEMINI_API_KEY" ]; then
    export GEMINI_API_KEY
    SETTINGS_FILE="$HOME/.gemini/antigravity-cli/settings.json"
    if [ ! -f "$SETTINGS_FILE" ]; then
        printf '{"modelProvider":"gemini"}\n' > "$SETTINGS_FILE"
        log "Configured modelProvider=gemini in $SETTINGS_FILE"
    fi
fi

if [ "$ADC_AUTH" = "true" ]; then
    export AGY_ADC_AUTH="true"
fi

if [ -n "$GOOGLE_CLOUD_LOCATION" ]; then
    export GOOGLE_CLOUD_LOCATION
fi

if [ -n "$GOOGLE_APPLICATION_CREDENTIALS" ]; then
    export GOOGLE_APPLICATION_CREDENTIALS
fi

cd "$WORKSPACE"

STOPPING=0
SLEEP_PID=""

cleanup() {
    STOPPING=1
    log "Stopping Antigravity Remote Control..."
    agy remote-control stop >/dev/null 2>&1 || true
    if [ -n "$SLEEP_PID" ]; then
        kill "$SLEEP_PID" 2>/dev/null || true
    fi
}

trap cleanup SIGTERM SIGINT

log "Antigravity CLI version: $(agy --version || echo 'unknown')"
log "Starting Remote Control daemon (name='${DEVICE_NAME}', workspace='${WORKSPACE}')..."

if agy remote-control start --name "$DEVICE_NAME"; then
    log "Remote Control daemon started."
    agy remote-control status || true
else
    log "WARNING: Failed to start Remote Control daemon."
    log "If this is your first run, authenticate interactively inside the container:"
    log "  1. Open a shell inside the add-on container (e.g. via SSH/Terminal add-on):"
    log "     docker exec -it addon_local_antigravity agy"
    log "     (or configure 'gemini_api_key' / 'adc_auth' in the add-on options)"
    log "  2. Once signed in, restart this add-on."
    log "Keeping container alive so you can complete setup without restart loops..."
fi

# Keep the container running and monitor for Supervisor shutdown signals.
while [ "$STOPPING" -eq 0 ]; do
    sleep 30 &
    SLEEP_PID=$!
    wait "$SLEEP_PID" || true
done

log "Shutdown complete."
