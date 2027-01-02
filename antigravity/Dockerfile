FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        git \
        jq \
        libgcc-s1 \
        libstdc++6 \
        openssh-client \
        procps \
        python-is-python3 \
        python3 \
        python3-pip \
        python3-venv \
        tini \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js 26 (includes npm and npx) for Node-based tools and MCP servers.
RUN curl -fsSL https://deb.nodesource.com/setup_26.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/* \
    && node --version \
    && npm --version \
    && npx --version \
    && python3 --version \
    && pip3 --version

# Install GitHub CLI (`gh`) from the official apt repository so it stays current.
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/* \
    && gh --version

# Install Antigravity CLI (`agy`) into a fixed location so HOME=/data at runtime
# keeps auth, settings, caches, and workspaces persistent without hiding the binary.
RUN HOME=/opt/agy-install bash -c 'curl -fsSL https://antigravity.google/cli/install.sh | bash' \
    && if [ -x /opt/agy-install/.local/bin/agy ]; then \
         ln -sf /opt/agy-install/.local/bin/agy /usr/local/bin/agy; \
       else \
         AGY_BIN="$(find /opt/agy-install -maxdepth 5 -type f -name agy -perm -111 | head -n 1)"; \
         test -n "$AGY_BIN" && ln -sf "$AGY_BIN" /usr/local/bin/agy; \
       fi \
    && agy --version

# Install Gortex CLI into /usr/local/bin so HOME=/data stays purely for state/config.
RUN GORTEX_INSTALL_DIR=/usr/local/bin GORTEX_NO_PATH=1 \
    bash -eo pipefail -c 'curl -fsSL https://get.gortex.dev | sh' \
    && gortex version

# Install uv (`uv` and `uvx`) from the official multi-arch distroless image
# into /usr/local/bin so HOME=/data stays purely for state, tools, and caches.
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/
RUN uv --version && uvx --version

ENV HOME=/data \
    XDG_CONFIG_HOME=/data/.config \
    XDG_CACHE_HOME=/data/.cache \
    PATH="/data/.local/bin:/usr/local/bin:${PATH}"

COPY run.sh /run.sh
RUN chmod +x /run.sh

WORKDIR /data

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/run.sh"]
