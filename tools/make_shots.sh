#!/usr/bin/env bash
# Renders the real build to assets/screenshots/*.png (960 by 720) with headless Chrome and tools/shot.html.
# assets/cover.png is the author's own, from the itch.io page; nothing here redraws it.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/build.sh >/dev/null
tmp="$(mktemp -d)"
trap 'kill $srv 2>/dev/null || true; rm -rf "$tmp"' EXIT
cp -r build/web/. "$tmp/"
cp tools/shot.html "$tmp/shot.html"
port=8793
python3 -m http.server -d "$tmp" $port >/dev/null 2>&1 &
srv=$!
sleep 1
mkdir -p assets/screenshots
n=1
for scene in start cup filthy upgrades dead; do
	out="assets/screenshots/0$n-$scene.png"
	google-chrome --headless=new --disable-gpu --hide-scrollbars --window-size=960,720 \
		--virtual-time-budget=3000 --screenshot="$PWD/$out" "http://localhost:$port/shot.html?scene=$scene" >/dev/null 2>&1
	echo "wrote $out"
	n=$((n + 1))
done
