#!/bin/bash
# Merge all the samples in raw/ into one table, data/dataset.csv (schema in SOURCE.md).

# Work from the repository root, so the script runs from any path.
cd "$(dirname "$0")/.." || exit 1

rm -f data/dataset.csv
mkdir -p data

echo "sample_time_utc,current_time_utc,current_wave_height_m,current_wave_direction_deg,current_wave_period_s,forecast_time_utc,lead_time_h,forecast_wave_height_m" > data/dataset.csv

# One row per forecast hour. The sample time comes from the folder and file name.
for f in raw/*/*.json; do
    day=$(basename "$(dirname "$f")")
    hhmm=$(basename "$f" .json)
    sample="${day}T${hhmm:0:2}:${hhmm:2:2}"

    jq -r --arg s "$sample" '
        ($s[0:13] + ":00:00Z" | fromdate) as $hour
        | range(0; .hourly.time | length) as $i
        | [$s, .current.time, .current.wave_height, .current.wave_direction, .current.wave_period,
           .hourly.time[$i],
           ((.hourly.time[$i] + ":00Z" | fromdate) - $hour) / 3600,
           .hourly.wave_height[$i]]
        | map(tostring) | join(",")' "$f"
done | sort >> data/dataset.csv
