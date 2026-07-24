#!/usr/bin/env zsh
# scan.sh — report which image-gen backends are installed.
# Codex is always available (the built-in codex_generate_image tool).
set -eu
for b in agy grok; do
  p=$(command -v "$b" 2>/dev/null) || p=""
  if [ -n "$p" ]; then echo "$b:present:$p"; else echo "$b:absent"; fi
done
echo "codex:present:built-in"