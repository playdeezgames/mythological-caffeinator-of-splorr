#!/usr/bin/env bash
# Native tests for the rules and the save, then a wasm type check.
set -euo pipefail
cd "$(dirname "$0")/.."
odin test src -define:ODIN_TEST_THREADS=1 -o:speed
odin check src -target:js_wasm32 -vet-shadowing -vet-unused
