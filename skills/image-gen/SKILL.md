---
name: image-gen
description: Generate an image through one of three backends — Codex (the built-in gpt-image-2 tool), Antigravity (the `agy` CLI in headless mode), or Grok (the `grok` CLI in headless mode). Scans for which backends are installed, asks the user which to use (the choice is cached in the session transcript), maps the requested aspect ratio to what the backend supports, and dispatches. On failure, disables a hard-failing backend for the session immediately and a soft-failing one after a second failure.
---

# Image Gen

Generate one image from a text prompt + an aspect ratio + an output path, using whichever backend the user picks.

## Backends

- **Codex** — the built-in `codex_generate_image` tool (gpt-image-2). Always available; supports arbitrary ratios.
- **Antigravity** — the `agy` CLI in headless mode. Detected by `which agy`. Invoked via `scripts/agy.sh`. Image model is Gemini-family; it has its own quota bucket separate from the chat quota.
- **Grok** — the `grok` CLI in headless mode. Detected by `which grok`. Invoked via `scripts/grok.sh`. Does NOT support arbitrary ratios — it auto-substitutes the closest supported ratio and the script reports the deviation.

Both `agy` and `grok` are agentic CLIs: when the prompt is code-able (e.g. "solid color with text") they will draw it with code instead of calling their image model. Every prompt sent to them MUST therefore begin with the force-image-model preamble (the scripts prepend it): *"Using your image-generation model directly (do NOT write code, do NOT use a graphics library to draw)…"*.

## Input

- `prompt` — the full generation prompt (text).
- `aspectRatio` — the desired ratio (e.g. `5:2`, `2.35:1`, `3:4`, `1:1`).
- `output` — absolute path to save the PNG.

If any is missing, ask once.

## Workflow

1. **Scan.** Run `scripts/scan.sh` (or `which agy` / `which grok`). Codex is always available. Record which backends are present.
2. **Choose (cached in the session).** If the user already named a backend earlier this session (it is in the transcript), reuse it. Otherwise ask once which backend to use, listing only the ones that scanned present. The answer stays in the transcript — do not write a file.
3. **Map the ratio.** Codex accepts any ratio. AGY and Grok have supported-ratio sets; if the requested ratio is not supported, use the closest and tell the user the deviation (the script reports it).
4. **Dispatch.**
   - Codex → call `codex_generate_image` with the prompt, `outputFormat: png`, `save: custom`, `saveDir` = the output's directory (the tool names the file; then rename/copy to the requested `output` path).
   - AGY → `bash scripts/agy.sh <prompt-file> <output> <run-dir>` (write the prompt to a temp file first).
   - Grok → `bash scripts/grok.sh <prompt-file> <output> <run-dir>`.
5. **Verify.** Confirm the PNG exists at `output` and is a valid image (`file <output>`). If the backend auto-substituted the ratio, report it.

## Failure handling

- **Hard failure** (the backend is down for the rest of the session): `429 RESOURCE_EXHAUSTED` / quota exhausted with a reset delay, `403` auth, model not found. Disable this backend for the session on the FIRST failure; do not retry it this session. Tell the user and re-ask which backend to use.
- **Soft failure** (transient): network timeout, 5xx, the CLI crashed mid-run. Keep the backend available; retry once. If it fails a second time, disable it for the session and re-ask.

Disabled-backends are tracked in the transcript (remember "Grok disabled this session — quota"); no file.

## Output

- The absolute path of the generated PNG.
- Any ratio deviation (e.g. "Grok does not support 5:2; used 2:1 (1408×704)").
- The backend used.

## MUST

- Prepend the force-image-model preamble for AGY and Grok (the scripts do this).
- Run AGY with `--sandbox` (without it, agy is read-only and image gen fails). Run Grok with `--always-approve --permission-mode bypassPermissions` (YOLO mode) in a workspace cwd.
- Give AGY/Grok a dedicated run directory (they create side files, e.g. agy creates a `venv`); clean it up or use a temp dir.
- Confirm the output file exists and is a valid image before reporting success.

## MUST NOT

- Call the Antigravity/Grok REST API. They are CLIs; use headless mode only.
- Use `antigravity.wezzard.com` — that is a retired API node. Use the local CLI.
- Let AGY/Grok draw the image with code when an image model is intended — always force the image model via the preamble.
- Retry a hard-failed backend within the same session.