# Changelog

## 0.6.2

- Add `libatomic1` to `apt-get install` so the pinned Node.js 26 tarball runs cleanly on Debian Bookworm (`libatomic.so.1` was previously pulled in transitively by the NodeSource `.deb`).

## 0.6.1

- Pin the `debian:bookworm-slim` base image and `ghcr.io/astral-sh/uv:0.14.0` by SHA256 OCI index digest instead of floating/latest tags.
- Replace unpinned remote installer scripts and apt installs in `Dockerfile` with pinned, checksum-verified releases for Node.js (`26.15.1`, SHA256), GitHub CLI (`2.108.0`, SHA256), Antigravity CLI (`1.6.7-6098544143237120`, SHA512), and Gortex (`v0.64.16`, SHA256).

## 0.6.0

- Install `uv` and `uvx` into `/usr/local/bin` from the official `ghcr.io/astral-sh/uv:latest` multi-arch image during the Docker build.
- Verify `uv --version` and `uvx --version` during Docker build and document them in `DOCS.md`.

## 0.5.0

- Install GitHub CLI (`gh`) from the official GitHub CLI apt repository during the Docker build.
- Verify `gh --version` during Docker build and document it in `DOCS.md`.

## 0.4.0

- Install Gortex CLI (`gortex`) into `/usr/local/bin` during the Docker build so it survives add-on updates without shadowing `/data/.local/bin`.
- Verify `gortex version` during Docker build and document one-time setup in `DOCS.md`.

## 0.3.0

- Install Node.js 26 (`node`, `npm`, `npx`) via NodeSource for Node-based tools and MCP servers.
- Add `python-is-python3`, `python3-pip`, and `python3-venv` alongside `python3`.

## 0.2.0

- Map Home Assistant's `/config` directory (`homeassistant_config`, read-write) into the add-on container.
- Add `config_dir` option (default `/config/antigravity`) linked to `~/.gemini/config` and initialize a starter `/config/antigravity/mcp_config.json` so MCP servers can be configured directly via Studio Code Server (VSCode).
- Automatically migrate existing files from `/data/.gemini/config` on upgrade without overwriting user-edited files, and warn on startup if `mcp_config.json` contains invalid JSON.

## 0.1.1

- Fix Docker build failure on Home Assistant Supervisor by pinning `FROM debian:bookworm-slim` directly instead of `ARG BUILD_FROM` (which Supervisor overrode with Alpine-based `ghcr.io/home-assistant/base:latest`).

## 0.1.0

- Initial Home Assistant add-on release for Google Antigravity CLI (`agy`) with Remote Control.
- Standard Debian Bookworm container (no `sbx` microVM sandboxing) with `tini` init and persistent `HOME=/data`.
- Supports `device_name`, `workspace`, `gemini_api_key`, ADC auth (`AGY_ADC_AUTH`), and optional `auto_update`.
- Maps `/share` (rw) with default workspace at `/share/antigravity`.
