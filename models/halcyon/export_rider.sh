#!/usr/bin/env bash
# Rebuild rider.glb for the viewer: halcyon.sp + rider_view.sp, with every bike part deleted so only rider_* parts export.
# Re-run after halcyon.sp, rider_view.sp or halcyon.glb change.
set -euo pipefail
cd "$(dirname "$0")"
SCULTA=${SCULTA:-../../target/release/sculta}
dels=$(python3 -I - <<'EOF'
import json, struct
b = open("halcyon.glb", "rb").read()
j = json.loads(b[20:20 + struct.unpack("<I", b[12:16])[0]])
print("\n".join(f'del("{n["name"]}")' for n in j["nodes"] if "mesh" in n))
EOF
)
{ cat halcyon.sp rider_view.sp; echo "$dels"; } | "$SCULTA" eval --strict --scene --out rider.glb | grep -E '^(OK|ERR)|^- rider_'
