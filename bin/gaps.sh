#!/bin/bash
# Print the hourly samples that are missing from raw/.
# cron runs collect.sh every hour at minute 00 (UTC file names),
# starting from the first run on the course server (see README.md).

cd "$(dirname "$0")/.." || exit 1

START="2026-12-04T14:00:00Z"

# Every full hour from START until now (minus 10 minutes, so a run
# that is still downloading is not counted as missing).
jq -nr --arg start "$START" --argjson now "$(date -u +%s)" '
    range($start | fromdate; $now - 600; 3600) | strftime("%Y-%m-%d %H%M")' |
while read day time; do
    if [ ! -f "raw/$day/$time.json" ]; then
        echo "$day ${time:0:2}:${time:2:2}"
    fi
done
