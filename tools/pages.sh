#!/usr/bin/env bash
# Builds the game and writes it to docs/ for GitHub Pages (served from main, /docs):
# https://playdeezgames.github.io/mythological-caffeinator-of-splorr/
# Uses the installed compiler's odin.js (it must match the compiler that built the wasm).
# docs/ is generated and wiped on each run. Never commits or pushes.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf docs
mkdir docs
odin build src -target:js_wasm32 -out:docs/metaphor.wasm -o:size
cp "$(odin root)/core/sys/wasm/js/odin.js" docs/odin.js
cp src/index.html src/app.css docs/
touch docs/.nojekyll
echo "docs/ ready: $(du -sh docs | cut -f1)"
