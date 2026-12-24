#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R "$here/." "$tmp/"
rm -rf "$tmp/.godot" "$tmp/patches"
mkdir -p "$tmp/patches"
cp "$here/../career_remote_storage/stock.gd" "$tmp/stock.gd"
for f in "$here/../career_remote_storage/patches/"*.gd; do
    sed 's@mod://stock.gd@res://stock.gd@g' "$f" > "$tmp/patches/$(basename "$f")"
done
"${GODOT:-godot}" --headless --path "$tmp" --editor --import --quit
"${GODOT:-godot}" --headless --path "$tmp" --quit-after 150
