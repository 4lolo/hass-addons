FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        git \
        jq \
        libatomic1 \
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

# Install Node.js 26 (includes npm and npx) from the official pinned tarball with SHA256 verification.
ARG NODE_VERSION=26.15.1
RUN set -eu; \
    case "$(dpkg --print-architecture)" in \
        amd64) NODE_ARCH=x64;   NODE_SHA256=1866b4e5a0116e006cdffd40c32980429760613406df18fa5e8900efd0a662cd ;; \
        arm64) NODE_ARCH=arm64; NODE_SHA256=445cbe20f8dd106dabd470c81bcb0f7758684dac81dc2b68dffcb8af6de927b5 ;; \
        *) echo "Unsupported architecture: $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.gz" -o /tmp/node.tar.gz; \
    echo "${NODE_SHA256}  /tmp/node.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/node.tar.gz --strip-components=1 --no-same-owner -C /usr/local; \
    rm -f /tmp/node.tar.gz /usr/local/CHANGELOG.md /usr/local/LICENSE /usr/local/README.md; \
    node --version; \
    npm --version; \
    npx --version; \
    python3 --version; \
    pip3 --version

# Install GitHub CLI (`gh`) from the pinned official release .deb with SHA256 verification.
ARG GH_VERSION=2.108.0
RUN set -eu; \
    ARCH="$(dpkg --print-architecture)"; \
    case "$ARCH" in \
        amd64) GH_SHA256=76a64c047e63e296c7dc193ec56918dd852b6da8f1dbeeab5e60eb1faed01b7f ;; \
        arm64) GH_SHA256=dc79baf37de1cd59e48ea51176ab2e2f86822da14fc1f7aec7a9c5f6792843ac ;; \
        *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${ARCH}.deb" -o /tmp/gh.deb; \
    echo "${GH_SHA256}  /tmp/gh.deb" | sha256sum -c -; \
    dpkg -i /tmp/gh.deb; \
    rm -f /tmp/gh.deb; \
    gh --version

# Install Antigravity CLI (`agy`) from the pinned official release tarball with SHA512 verification
# into a fixed location so HOME=/data at runtime keeps auth, settings, caches, and workspaces
# persistent without hiding the binary.
ARG AGY_VERSION=1.6.7-6098544143237120
RUN set -eu; \
    case "$(dpkg --print-architecture)" in \
        amd64) \
            AGY_URL="https://storage.googleapis.com/antigravity-public/antigravity-cli/${AGY_VERSION}/linux-x64/cli_linux_x64.tar.gz"; \
            AGY_SHA512=2de21550d8eebf98b21e7c5bbb430dadece3dc66a1ae021cab3feeab2fe42b76fc5729f446f4d7158f645225034b78465dcbdbcda4b7cab20500744de58fba6b ;; \
        arm64) \
            AGY_URL="https://storage.googleapis.com/antigravity-public/antigravity-cli/${AGY_VERSION}/linux-arm/cli_linux_arm64.tar.gz"; \
            AGY_SHA512=07912ba513449f8804faf28dccf258482a104121f1c661f517f61dba1518533abcccef3451ef7b0463648a7260745ef2f088964a1c2de82d9727aacbab57eddd ;; \
        *) echo "Unsupported architecture: $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "$AGY_URL" -o /tmp/agy.tar.gz; \
    echo "${AGY_SHA512}  /tmp/agy.tar.gz" | sha512sum -c -; \
    mkdir -p /opt/agy-install/.local/bin; \
    tar -xzf /tmp/agy.tar.gz -C /opt/agy-install/.local/bin antigravity; \
    mv /opt/agy-install/.local/bin/antigravity /opt/agy-install/.local/bin/agy; \
    chmod 0755 /opt/agy-install/.local/bin/agy; \
    ln -sf /opt/agy-install/.local/bin/agy /usr/local/bin/agy; \
    rm -f /tmp/agy.tar.gz; \
    agy --version

# Install Gortex CLI from the pinned official release tarball with SHA256 verification
# into /usr/local/bin so HOME=/data stays purely for state/config.
ARG GORTEX_VERSION=v0.64.16
RUN set -eu; \
    ARCH="$(dpkg --print-architecture)"; \
    case "$ARCH" in \
        amd64) GORTEX_SHA256=077c757b5b045db6133bcd28504f6fd81e852afcb497fc84eebf7036a4af4153 ;; \
        arm64) GORTEX_SHA256=dbf043992e8c6ce585f3e2781da1b425e08d243700c586db2d3b3366fe9ab310 ;; \
        *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/zzet/gortex/releases/download/${GORTEX_VERSION}/gortex_linux_${ARCH}.tar.gz" -o /tmp/gortex.tar.gz; \
    echo "${GORTEX_SHA256}  /tmp/gortex.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/gortex.tar.gz -C /usr/local/bin gortex; \
    chmod 0755 /usr/local/bin/gortex; \
    rm -f /tmp/gortex.tar.gz; \
    gortex version

# Install uv (`uv` and `uvx`) from the pinned official multi-arch distroless image
# into /usr/local/bin so HOME=/data stays purely for state, tools, and caches.
COPY --from=ghcr.io/astral-sh/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f /uv /uvx /usr/local/bin/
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
