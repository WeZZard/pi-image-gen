#!/usr/bin/env zsh
# agy.sh <prompt-file> <output-png> <run-dir>
# Generate one image with Antigravity's `agy` CLI in headless mode, forcing the
# image-generation model (not code drawing). Runs in sandbox so tool use is
# enabled; auto-approves permissions; logs to <run-dir>/agy.log.
set -eu
prompt_file=$1; out=$2; run=$3
mkdir -p "$run"
body=$(cat "$prompt_file")
full="Using your image-generation model directly (do NOT write code, do NOT use a graphics library to draw the image), generate one image matching the spec below and SAVE the PNG to $(realpath "$out" 2>/dev/null || echo "$out"). Do not do anything else. When done, confirm the absolute path you saved to.

--- SPEC ---
$body"
agy --sandbox --dangerously-skip-permissions --print-timeout 6m --log-file "$run/agy.log" -p "$full"
# verify
if [ -f "$out" ]; then echo "agy: ok $(file "$out" | sed 's/.*PNG image data, //;s/,.*//')"; else echo "agy: MISSING $out"; fi