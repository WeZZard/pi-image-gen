# pi-image-gen

A [pi](https://pi.dev) package providing image generation through three backends:

- **Codex** — the built-in `codex_generate_image` tool (gpt-image-2). Always available; arbitrary ratios.
- **Antigravity** — the `agy` CLI in headless mode (`--sandbox`). Detected by `which agy`.
- **Grok** — the `grok` CLI in headless YOLO mode. Detected by `which grok`. Auto-substitutes the closest supported ratio when the requested one is unsupported.

## How it works

The `image-gen` skill scans for installed backends, asks the user which to use (the choice is cached in the session transcript — no state file), maps the requested aspect ratio to what the backend supports, and dispatches. AGY and Grok are forced to use their image-generation model (not draw with code) via a preamble the scripts prepend. On failure: a hard failure (429 quota / 403 / model missing) disables the backend for the session immediately; a soft failure (timeout / 5xx) disables it after a second failure.

## Install

```bash
pi install git:github.com/WeZZard/pi-image-gen
```

Standalone, or as a bundled dependency of `pi-cover-image`.

## Layout

```
skills/image-gen/
  SKILL.md              scan → choose (cached in transcript) → map ratio → dispatch → verify
  scripts/
    scan.sh             report which backends are present
    agy.sh              <prompt-file> <output-png> <run-dir>  — agy headless, force image model
    grok.sh             <prompt-file> <output-png> <run-dir>  — grok headless YOLO, force image model
package.json
```

## MUST NOT

- Do not call the Antigravity/Grok REST API — they are CLIs; use headless mode.
- Do not use `antigravity.wezzard.com` — retired API node.
- Do not let AGY/Grok draw with code when an image model is intended — the scripts force the image model.