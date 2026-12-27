# Home Assistant Add-on: Immich Pet Tagger

Automatically detects and tags your pets as people in [Immich](https://github.com/immich-app/immich), using YOLO for animal detection and CLIP embeddings for recognition.

Based on [tedornitier/immich-pet-tagger](https://github.com/tedornitier/immich-pet-tagger) (CPU image).

## Configuration

### Required options

| Option | Description |
| --- | --- |
| `immich_url` | URL where the add-on can reach your Immich server (e.g. `http://192.168.1.100:2283`). |
| `immich_api_key` | Immich API key generated under **Account Settings → API Keys**. |

#### Required Immich API key permissions

- `asset.read`
- `asset.view`
- `person.create`
- `person.read`
- `person.update`
- `person.delete`
- `person.reassign`
- `face.create`
- `face.read`
- `face.delete`
- `user.read`
- `tag.create` *(only if `tag_name` is set)*
- `tag.asset` *(only if `tag_name` is set)*

### Optional options

| Option | Default | Description |
| --- | --- | --- |
| `immich_external_url` | *(same as `immich_url`)* | URL your browser uses to open Immich photo links. |
| `tag_name` | `immich-pet-tagger` | Immich tag applied to photos tagged by this add-on. Clear it to disable tagging. |
| `poll_interval` | `3600` | Seconds between background scans. |
| `threshold` | `0.8` | Minimum confidence (0–1) to tag a YOLO animal crop. |
| `threshold_fallback` | `0.85` | Minimum confidence (0–1) when classifying the full image (no YOLO crop). |
| `yolo_conf` | `0.2` | Minimum YOLO detection confidence (0–1). |
| `iou_threshold` | `0.7` | YOLO NMS IoU threshold (0–1). |
| `yolo_input_size` | `640` | YOLO input resolution (multiple of 32). |
| `yolo_model_name` | `yolov8n.pt` | Ultralytics YOLO weights file name. |
| `clip_model_name` | `ViT-B-16` | `open_clip` model architecture. |
| `clip_pretrained` | `openai` | `open_clip` pretrained weights tag. |
| `model_workers` | `1` | Parallel YOLO/CLIP inference threads. Keep `1` on CPU to avoid duplicating models in RAM. |
| `scan_workers` | `8` | Concurrent thumbnail fetches during scans. |
| `yolo_batch_size` | `32` | Max images per YOLO inference batch. |
| `clip_batch_size` | `32` | Max images per CLIP embedding batch. |
| `embed_cache_size` | `5000` | Max embeddings kept in the in-memory LRU cache. |
| `long_request_timeout` | `120` | Max seconds for CPU-heavy UI requests. |

## First run & storage

On the first scan or UI action that needs detection/classification, the add-on downloads the YOLO model (~6 MB) and CLIP model (~350 MB) into `/data`. All pet configurations, reference data, caches, and models persist in `/data`.

## Web UI

Home Assistant **Ingress** is enabled by default and adds a **Pet Tagger** panel in the sidebar. Direct access on port `8000` is disabled by default because the upstream web UI has no authentication.
