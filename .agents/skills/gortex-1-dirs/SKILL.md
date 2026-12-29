---
name: gortex-1-dirs
description: "Work in the . +1 dirs area — 5 symbols across 2 files (100% cohesion)"
---

# . +1 dirs

5 symbols | 2 files | 100% cohesion

## When to Use

Use this skill when working on files in:
- ``
- `immich-pet-tagger/run.py`

## Key Files

| File | Symbols |
|------|---------|
| `` | get, strip, items |
| `immich-pet-tagger/run.py` | load_options, main |

## Entry Points

- `immich-pet-tagger/run.py::main`
- `immich-pet-tagger/run.py::load_options`

## How to Explore

```
analyze(operation:"communities", id:"community-1")
explore(operation:"context", task:"understand . +1 dirs", format:"gcx")
relations(operation:"usages", target:{symbol:"immich-pet-tagger/run.py::main"}, format:"gcx")
```

_`format: "gcx"` returns the [GCX1 compact wire format](../../docs/wire-format.md) — round-trippable, ~27% fewer tokens than JSON. Drop it for JSON output; agents using `@gortex/wire` or the Go `github.com/gortexhq/gcx-go` package decode either._
