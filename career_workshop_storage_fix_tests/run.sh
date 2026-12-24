#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R "$here/." "$tmp/"
rm -rf "$tmp/.godot"
cp "$here/../career_workshop_storage_fix/main.gd" "$tmp/main.gd"
"${GODOT:-godot}" --headless --path "$tmp" --editor --import --quit
"${GODOT:-godot}" --headless --path "$tmp" --quit-after 150
