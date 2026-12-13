#!/bin/sh
# Usage: scenes/bedroom/build.sh OUTDIR module1 [module2 ...]
# Concatenates room.sp plus the named modules (modules/<name>.sp), runs the strict check,
# exports OUTDIR/scene.glb, and renders OUTDIR/iso.png plus OUTDIR/close.png if cams/close.json exists.
# Use "all" as the only module name to build every module in modules/.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
SCULTA="${SCULTA:-/Users/dustin/projects/sculta/target/release/sculta}"
OUT="$1"; shift
mkdir -p "$OUT"
if [ "$1" = "all" ]; then set -- $(ls "$HERE/modules" | sed 's/\.sp$//'); fi
{ cat "$HERE/room.sp"; for m in "$@"; do echo; echo "# --- module: $m ---"; cat "$HERE/modules/$m.sp"; done; } > "$OUT/combined.sp"
"$SCULTA" eval --strict --scene --out "$OUT/scene.glb" < "$OUT/combined.sp" > "$OUT/log.txt" 2>&1 || { cat "$OUT/log.txt"; exit 1; }
awk -v n="${LINES_SHOWN:-80}" 'NR<=n' "$OUT/log.txt"
for c in iso close; do
  [ -f "$HERE/cams/$c.json" ] && "$SCULTA" render --strict --scene --camera "$HERE/cams/$c.json" --out "$OUT/$c.png" < "$OUT/combined.sp" > /dev/null
done
echo "built: $OUT/scene.glb $OUT/iso.png"
