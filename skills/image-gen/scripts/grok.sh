#!/usr/bin/env zsh
# grok.sh <prompt-file> <output-png> <run-dir>
# Generate one image with the `grok` CLI in headless YOLO mode, forcing the
# image-generation model (not code drawing). Auto-approves all tool executions.
# Grok's image model does not support arbitrary ratios; it auto-substitutes
# the closest supported ratio — the caller should pass the closest supported
# ratio in the prompt and report any deviation.
set -eu
prompt_file=$1; out=$2; run=$3
mkdir -p "$run"
body=$(cat "$prompt_file")
full="Using your image-generation model directly (do NOT write code, do NOT use a graphics library to draw the image), generate one image matching the spec below and SAVE the PNG to $(realpath "$out" 2>/dev/null || echo "$out"). Do not do anything else. When done, confirm the absolute path you saved to and note if you had to substitute the aspect ratio.

--- SPEC ---
$body"
grok --always-approve --permission-mode bypassPermissions --max-turns 30 --output-format plain --cwd "$run" -p "$full"
if [ -f "$out" ]; then echo "grok: ok $(file "$out" | sed 's/.*PNG image data, //;s/,.*//')"; else echo "grok: MISSING $out"; fi