# Antigravity (Home Assistant Add-on)

Lightweight container running Google Antigravity CLI (`agy`) with **Remote Control** — no `sbx` microVM sandboxing required.

- **Architecture:** `amd64`, `aarch64`
- **Networking:** Outbound Remote Control tunnel only (no inbound ports required)
- **Persistent storage:** `/data` (`HOME=/data`)
- **Mapped folders:** `/share` (rw; default workspace `/share/antigravity`)

See [DOCS.md](./DOCS.md) for authentication and configuration details.
