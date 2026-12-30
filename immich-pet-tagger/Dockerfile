ARG BUILD_FROM=ghcr.io/tedornitier/immich-pet-tagger:v1.11.0-cpu
FROM ${BUILD_FROM}

# Apply Debian security updates on top of the upstream image.
RUN DEBIAN_FRONTEND=noninteractive apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y --no-install-recommends \
        -o Dpkg::Options::="--force-confdef" \
        -o Dpkg::Options::="--force-confold" \
    && rm -rf /var/lib/apt/lists/*

# Rewrite root-relative frontend/API paths to relative paths so the web UI works
# under both Home Assistant Ingress (/api/hassio_ingress/<token>/) and direct port access.
RUN python -c 'import pathlib, re; q = chr(39) + chr(34) + chr(96); pat = re.compile("(?<=[" + q + "])/(api/|static/|accuracy[.]html)"); [p.write_text(pat.sub(r"\1", p.read_text(encoding="utf-8")), encoding="utf-8") for p in map(pathlib.Path, ["/app/static/index.html", "/app/static/accuracy.html", "/app/static/app.js", "/app/api.py"]) if p.exists()]'

COPY run.py /run.py

WORKDIR /data
CMD ["python", "/run.py"]
