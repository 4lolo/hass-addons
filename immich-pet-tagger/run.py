"""Home Assistant add-on entrypoint for immich-pet-tagger.

Reads /data/options.json, maps options to the environment variables expected by
immich-pet-tagger, and execs /app/main.py so Supervisor signals reach uvicorn.
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

OPTIONS_PATH = Path("/data/options.json")

OPTION_ENV_MAP = {
    "immich_url": "IMMICH_URL",
    "immich_api_key": "IMMICH_API_KEY",
    "immich_external_url": "IMMICH_EXTERNAL_URL",
    "tag_name": "TAG_NAME",
    "poll_interval": "POLL_INTERVAL",
    "threshold": "THRESHOLD",
    "threshold_fallback": "THRESHOLD_FALLBACK",
    "yolo_conf": "YOLO_CONF",
    "iou_threshold": "IOU_THRESHOLD",
    "yolo_input_size": "YOLO_INPUT_SIZE",
    "yolo_model_name": "YOLO_MODEL_NAME",
    "clip_model_name": "CLIP_MODEL_NAME",
    "clip_pretrained": "CLIP_PRETRAINED",
    "model_workers": "MODEL_WORKERS",
    "scan_workers": "SCAN_WORKERS",
    "yolo_batch_size": "YOLO_BATCH_SIZE",
    "clip_batch_size": "CLIP_BATCH_SIZE",
    "embed_cache_size": "EMBED_CACHE_SIZE",
    "long_request_timeout": "LONG_REQUEST_TIMEOUT",
}


def load_options() -> dict:
    if not OPTIONS_PATH.exists():
        print(f"ERROR: {OPTIONS_PATH} not found.", file=sys.stderr, flush=True)
        sys.exit(1)
    with OPTIONS_PATH.open("r", encoding="utf-8") as f:
        return json.load(f)


def main() -> None:
    options = load_options()

    immich_url = str(options.get("immich_url", "")).strip()
    immich_api_key = str(options.get("immich_api_key", "")).strip()

    if not immich_url:
        print("ERROR: 'immich_url' option is required.", file=sys.stderr, flush=True)
        sys.exit(1)
    if not immich_api_key:
        print(
            "ERROR: 'immich_api_key' option is required. "
            "Generate one in Immich under Account Settings -> API Keys.",
            file=sys.stderr,
            flush=True,
        )
        sys.exit(1)

    for opt_key, env_key in OPTION_ENV_MAP.items():
        value = options.get(opt_key)
        if value is None:
            continue
        text = str(value).strip()
        if text == "":
            continue
        os.environ[env_key] = text

    if not os.environ.get("IMMICH_EXTERNAL_URL"):
        os.environ["IMMICH_EXTERNAL_URL"] = immich_url

    os.environ["DATA_DIR"] = "/data"

    print(
        f"Starting Immich Pet Tagger (IMMICH_URL={os.environ['IMMICH_URL']}, "
        f"POLL_INTERVAL={os.environ.get('POLL_INTERVAL', '3600')}s, "
        f"DATA_DIR=/data)",
        flush=True,
    )
    os.execv(sys.executable, [sys.executable, "/app/main.py"])


if __name__ == "__main__":
    main()
