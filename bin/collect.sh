#!/bin/bash
# Collect one sample from the Open-Meteo Marine API (see SOURCE.md)
# and save it as raw/YYYY-mm-dd/HHMM.json (UTC).

# Work from the repository root, so the script runs from any path (also from cron).
cd "$(dirname "$0")/.." || exit 1

URL="https://marine-api.open-meteo.com/v1/marine?latitude=21.67&longitude=-158.12&current=wave_height,wave_direction,wave_period&hourly=wave_height&forecast_days=3"
AGENT="WaimeaWaves/1.0 (Liam Shaar and Ori Gat; liam.shaar@post.runi.ac.il; +https://github.com/liamshaar/it_project_liam_ori) curl"

DAY=$(date -u +"%Y-%m-%d")
TIME=$(date -u +"%H%M")

# Download to a temporary file outside raw/ first.
TMP=$(mktemp)
CODE=$(curl -s --retry 3 --retry-delay 10 --max-time 60 --user-agent "$AGENT" -o "$TMP" -w "%{http_code}" "$URL")

# Check 1: the server answered 200 (success).
if [ "$CODE" != "200" ]; then
    echo "$(date -u) ERROR: HTTP code $CODE"
    rm -f "$TMP"
    exit 1
fi

# Check 2: the file is not empty.
if [ ! -s "$TMP" ]; then
    echo "$(date -u) ERROR: empty file"
    rm -f "$TMP"
    exit 1
fi

# Check 3: the file is valid JSON and has the current wave height.
if ! jq -e '.current.wave_height' "$TMP" > /dev/null; then
    echo "$(date -u) ERROR: bad JSON"
    rm -f "$TMP"
    exit 1
fi

# All checks passed: move the sample into raw/.
mkdir -p "raw/$DAY"
chmod 644 "$TMP"
mv "$TMP" "raw/$DAY/$TIME.json"
