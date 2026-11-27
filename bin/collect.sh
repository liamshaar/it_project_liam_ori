#!/bin/bash
# Collect one sample from the Open-Meteo Marine API (see SOURCE.md)
# and save it as raw/YYYY-mm-dd/HHMM.json (UTC).

# Work from the repository root, so the script runs from any path (also from cron).
cd "$(dirname "$0")/.." || exit 1

URL="https://marine-api.open-meteo.com/v1/marine?latitude=21.67&longitude=-158.12&current=wave_height,wave_direction,wave_period&hourly=wave_height&forecast_days=3"

DAY=$(date -u +"%Y-%m-%d")
TIME=$(date -u +"%H%M")

mkdir -p "raw/$DAY"

curl -s "$URL" > "raw/$DAY/$TIME.json"
