# Home Assistant Add-on: Antigravity

Runs the Google Antigravity CLI (`agy`) with **Remote Control** in a standard lightweight container (no `sbx` microVM sandboxing), so you can connect to it from your browser or mobile device via Antigravity Remote Control.

> **Security note:** This add-on runs without microVM sandboxing (`sbx`) and has read-write access to `/share` (with its default workspace at `/share/antigravity`). Only install it on a Home Assistant host you trust.

## Configuration

| Option | Default | Description |
| --- | --- | --- |
| `device_name` | `home-assistant` | Friendly name shown in Antigravity Remote Control (`agy remote-control start --name`). |
| `workspace` | `/share/antigravity` | Default working directory inside the container (created automatically on start). |
| `gemini_api_key` | *(empty)* | Optional Gemini API key for headless auth. When set, initializes `"modelProvider": "gemini"` in `~/.gemini/antigravity-cli/settings.json` if the file does not exist yet. |
| `adc_auth` | `false` | Enables Google Cloud Application Default Credentials (`AGY_ADC_AUTH=true`). |
| `google_cloud_location` | *(empty)* | Optional `GOOGLE_CLOUD_LOCATION` (e.g. `global`, `us`, `eu`) when using ADC. |
| `google_application_credentials` | *(empty)* | Optional path to a service account / ADC JSON file (e.g. `/data/adc.json`). |
| `auto_update` | `false` | Re-run the official `agy` installer script on every add-on start. |

## Mapped Folders

- `/share` (`read_only: false`) — Shared add-on folder; Antigravity uses `/share/antigravity` as its default data/workspace directory
- `/data` — Persistent add-on storage (`HOME=/data`, auth credentials, settings, and caches)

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
```
