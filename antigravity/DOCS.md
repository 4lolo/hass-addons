# Home Assistant Add-on: Antigravity

Runs the Google Antigravity CLI (`agy`) with **Remote Control** in a standard lightweight container (no `sbx` microVM sandboxing), so you can connect to it from your browser or mobile device via Antigravity Remote Control.

> **Security note:** This add-on runs without microVM sandboxing (`sbx`) and has read-write access to `/config` and `/share` (with its default workspace at `/share/antigravity` and config directory at `/config/antigravity`). Only install it on a Home Assistant host you trust.

## Configuration

| Option | Default | Description |
| --- | --- | --- |
| `device_name` | `home-assistant` | Friendly name shown in Antigravity Remote Control (`agy remote-control start --name`). |
| `workspace` | `/share/antigravity` | Default working directory inside the container (created automatically on start). |
| `config_dir` | `/config/antigravity` | Directory exposed for Antigravity global configuration (`~/.gemini/config`), including `mcp_config.json`. |
| `gemini_api_key` | *(empty)* | Optional Gemini API key for headless auth. When set, initializes `"modelProvider": "gemini"` in `~/.gemini/antigravity-cli/settings.json` if the file does not exist yet. |
| `adc_auth` | `false` | Enables Google Cloud Application Default Credentials (`AGY_ADC_AUTH=true`). |
| `google_cloud_location` | *(empty)* | Optional `GOOGLE_CLOUD_LOCATION` (e.g. `global`, `us`, `eu`) when using ADC. |
| `google_application_credentials` | *(empty)* | Optional path to a service account / ADC JSON file (e.g. `/data/adc.json`). |
| `auto_update` | `false` | Re-run the official `agy` installer script on every add-on start. |

## Included Runtimes

The container comes preinstalled with:

- **Node.js 26** (`node`, `npm`, `npx`) — pinned official release (`26.15.1`, SHA256-verified) for `npx`-based MCP servers and JS/TS tooling
- **Python 3** (`python3`, `python`, `pip3`, `venv`) — create virtual environments via `python3 -m venv` (Debian Bookworm enforces PEP 668 for global `pip` installs)
- **uv** (`uv`, `uvx`) — fast Python package and tool runner installed at `/usr/local/bin` from the pinned `ghcr.io/astral-sh/uv:0.14.0` image digest (ready for `uvx`-based MCP servers; caches persist under `/data/.cache/uv` and installed tool binaries under `/data/.local/bin`)
- **Gortex** (`gortex`) — local code-graph engine installed at `/usr/local/bin/gortex` (pinned `v0.64.16`, SHA256-verified); run `gortex install --start` once inside the container to wire up MCP, hooks, and skills (persisted under `/config/antigravity` via `~/.gemini/config`) and `gortex init --analyze` per repository. Avoid running the bare installer script inside the container, as it writes to `/data/.local/bin` and would shadow `/usr/local/bin/gortex` on future add-on updates.
- **GitHub CLI** (`gh`) — pinned official release (`2.108.0`, SHA256-verified `.deb`); run `gh auth login` once inside the container (credentials persist under `/data/.config/gh`).

## Mapped Folders

- `/config` (`read_only: false`) — Home Assistant configuration directory; Antigravity links `~/.gemini/config` to `/config/antigravity` (or your custom `config_dir`) so `mcp_config.json` and global customizations can be edited directly in Studio Code Server (VSCode)
- `/share` (`read_only: false`) — Shared add-on folder; Antigravity uses `/share/antigravity` as its default data/workspace directory
- `/data` — Persistent private add-on storage (`HOME=/data`, auth credentials, conversation history, and caches)

## Configuring MCP Servers

On startup, the add-on creates `/config/antigravity/mcp_config.json` (if missing or empty) and symlinks `~/.gemini/config` to `/config/antigravity` (configurable via `config_dir`).

You can edit `/config/antigravity/mcp_config.json` directly in Home Assistant's **Studio Code Server (VSCode)** add-on or any file editor. Both **Streamable HTTP** (remote) and **Stdio** (local command) MCP servers are supported:

```json
{
  "mcpServers": {
    "home-assistant": {
      "url": "http://homeassistant.local:8123/api/mcp",
      "headers": {
        "Authorization": "Bearer YOUR_LONG_LIVED_ACCESS_TOKEN"
      }
    },
    "local-python-tool": {
      "command": "python3",
      "args": ["/share/antigravity/my_mcp_server.py"],
      "env": {
        "EXAMPLE_ENV": "value"
      }
    }
  }
}
```

> **Note:** Changes saved via `agy mcp add` / `remove` / `enable` / `disable` or the Antigravity UI are written directly to the same `/config/antigravity/mcp_config.json` file. After editing the file in VSCode, restart the add-on (or use `/mcp` in Antigravity) to reload server connections if needed.

Because the entire `~/.gemini/config` directory is linked to `config_dir`, you can also place global Antigravity customizations (`GEMINI.md`, `skills/`, `hooks.json`) in `/config/antigravity/` while OAuth tokens and conversation history remain private in `/data/.gemini/antigravity-cli/`. When `config_dir` is on a different mount from `/data`, `config_dir/plugins` is automatically linked back to `/data/.gemini/plugins` so marketplace plugin installs and updates avoid cross-device rename (`EXDEV`) errors.

## First-Time Setup & Authentication

No inbound ports are required — Remote Control opens an outbound tunnel to `antigravity.google.com`.

Choose one authentication method:

### Option A: Interactive sign-in (Google account / Workspace / SSO)
1. Start the add-on (if not signed in yet, it stays running without crash-looping).
2. Open a shell into the container (for example via the Terminal & SSH add-on with protection mode off):
   ```bash
   docker exec -it addon_<repo_slug>_antigravity agy
   ```
   *(For a local add-on install, the container name is typically `addon_local_antigravity`.)*
3. Complete the sign-in flow and exit (`Ctrl+D Ctrl+D`).
4. Restart the add-on. It will automatically start `agy remote-control start --name <device_name>`.

### Option B: Headless Gemini API key
Set `gemini_api_key` in the add-on configuration and restart.

### Option C: Google Cloud ADC
1. Place your credentials file under `/data` (for example `/data/adc.json`).
2. Set `adc_auth: true` and `google_application_credentials: /data/adc.json` (and optionally `google_cloud_location: global`).
3. Restart the add-on.

## Useful Commands

Inside the container:
```bash
agy remote-control status
agy remote-control start --name "home-assistant"
agy remote-control stop
agy mcp list
```
