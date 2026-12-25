#!/usr/bin/env bash
# Rebuild crew.glb, kit.glb and their previews.
set -euo pipefail
cd "$(dirname "$0")"
for n in crew kit; do
  "${SCULTA:-../../target/release/sculta}" eval --strict --scene --out "$n.glb" --render "$n.png" --size 1000 < "$n.sp"
done
