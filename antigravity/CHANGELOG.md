# Changelog

## 0.1.1

- Fix Docker build failure on Home Assistant Supervisor by pinning `FROM debian:bookworm-slim` directly instead of `ARG BUILD_FROM` (which Supervisor overrode with Alpine-based `ghcr.io/home-assistant/base:latest`).

## 0.1.0

- Initial Home Assistant add-on release for Google Antigravity CLI (`agy`) with Remote Control.
- Standard Debian Bookworm container (no `sbx` microVM sandboxing) with `tini` init and persistent `HOME=/data`.
- Supports `device_name`, `workspace`, `gemini_api_key`, ADC auth (`AGY_ADC_AUTH`), and optional `auto_update`.
- Maps `/share` (rw) with default workspace at `/share/antigravity`.
