#!/bin/sh
if [ -f "$LANE_CACHE_DIR/marker.txt" ]; then echo "cache marker: PRESENT"; else echo "cache marker: ABSENT"; fi
echo "marker-written-by-r3-cache-hit" > "$LANE_CACHE_DIR/marker.txt"
echo fixture-r3-cache-hit
# v3: changed pins; marker expected absent
