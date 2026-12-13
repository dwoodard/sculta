#!/bin/sh
# Rebuild the combined bedroom from every module on the current branch and publish it to the viewer.
# Usage: scenes/bedroom/place.sh
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
LINES_SHOWN=0 "$HERE/build.sh" /tmp/bedroom-out all > /dev/null
cp /tmp/bedroom-out/scene.glb "$HERE/../workshop/bedroom.glb"
echo "published: scenes/workshop/bedroom.glb ($(ls "$HERE/modules" | tr '\n' ' '))"
