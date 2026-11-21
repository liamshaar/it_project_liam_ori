# Open-Meteo Marine: wave forecasts for Waimea Bay, Hawaii

**Team:** Liam Shaar, Ori Gat
**Repository:** https://github.com/liamshaar/it_project_liam_ori
**Data:** Open-Meteo.com, licensed under CC BY 4.0

## 1. Data source

| | |
|---|---|
| Name | Open-Meteo Marine Weather API |
| URL | https://marine-api.open-meteo.com/v1/marine?latitude=21.67&longitude=-158.12&current=wave_height,wave_direction,wave_period&hourly=wave_height&forecast_days=3 |
| Documentation | https://open-meteo.com/en/docs/marine-weather-api |
| Data format | JSON |
| API key / username | Not required |
| License | Data under CC BY 4.0 (credit to Open-Meteo required). The free API is for non-commercial use only: fewer than 10,000 calls per day, 5,000 per hour and 600 per minute. |
| Sampling frequency | Once per hour (24 samples per day) |

## 2. What we collect

Each sample is one request for one point at Waimea Bay (North Shore, Oahu). It returns:

- The **current** wave conditions: height, direction and period. These are updated every 15 minutes.
- An **hourly forecast** of wave height for 72 hours: from 00:00 (UTC) of the sample's day, 3 days ahead.

Every new model run overwrites the old forecast, so the forecast as it was issued is lost unless we save it. Because we sample every hour, each future hour is forecast many times, each time from further away.

The core of the project is comparing these saved forecasts with **reality**: the real wave measurements of NOAA buoy 51201 at Waimea Bay. Following the course timeline, the buoy will be added as our second source in week 7. Until then, the "current" values (the model's own estimate of the waves now) give a first point of comparison. Together, this lets us ask: **how accurate are wave forecasts several days ahead, and are they worse during big swells?**

All times are in UTC. The raw file names use UTC too: `raw/2026-11-20/1048.json` was taken at 10:48 UTC.

## 3. Schema (data/dataset.csv)

One row per sample per forecast hour, so each sample becomes 72 rows.

| Column | Content | Units / format |
|---|---|---|
| sample_time_utc | When we took the sample (from the folder and file name) | YYYY-MM-DDTHH:MM, UTC |
| current_time_utc | Time of the "current" values | YYYY-MM-DDTHH:MM, UTC |
| current_wave_height_m | Wave height now | meters |
| current_wave_direction_deg | Wave direction now | degrees (0-360, 0 = north) |
| current_wave_period_s | Time between waves now | seconds |
| forecast_time_utc | The hour the forecast is for | YYYY-MM-DDTHH:MM, UTC |
| lead_time_h | How many hours ahead the forecast is (forecast hour minus the sample's hour). Negative means an hour that already passed that day. | hours (integer) |
| forecast_wave_height_m | Forecast wave height for that hour | meters |

Example rows (from `raw/2026-11-18/1117.json`):

    sample_time_utc,current_time_utc,current_wave_height_m,current_wave_direction_deg,current_wave_period_s,forecast_time_utc,lead_time_h,forecast_wave_height_m
    2026-11-18T11:17,2026-11-18T11:15,1.94,48,8.8,2026-11-18T08:00,-3,1.98
    2026-11-18T11:17,2026-11-18T11:15,1.94,48,8.8,2026-11-18T09:00,-2,1.96

## 4. Why these columns

**Kept:** everything that changes between samples, plus what we need to measure forecast error: when the forecast was made, which hour it is for, how far ahead it was, the forecast height and the current height (and, from week 7, the buoy's measured height). We also keep wave direction and period, because they describe the type of swell. With them we can check whether forecasts are worse for big or long-period swells.

**Not kept:**
- `latitude`, `longitude`, `elevation`: always the same. The API moves our point to the nearest grid point (21.708, -158.208).
- `timezone`, `timezone_abbreviation`, `utc_offset_seconds`: always GMT / 0.
- `generationtime_ms`: how long the server took to answer. It says nothing about the waves.
- `current_units`, `hourly_units`: always m, °, s. We write the units once, in the column names and in this file.
- `current.interval`: always 900 seconds.

**Missing (planned for week 7):** real measurements. The "current" values are still the model's estimate, not a measurement. The comparison with NOAA buoy 51201 at Waimea Bay is the main goal of the project, and its columns will be added to this schema when the buoy is added as our second source.

**Limitations:** the free API has no uptime guarantee, so some hourly samples may be missing; the forecast covers one grid point only; and the hourly forecast also includes hours earlier on the same day (negative lead time).

## 5. Translation table

| Field in the source (JSON) | Column in the schema |
|---|---|
| folder and file name (`raw/YYYY-mm-dd/HHMM.json`) | sample_time_utc |
| `current.time` | current_time_utc |
| `current.wave_height` | current_wave_height_m |
| `current.wave_direction` | current_wave_direction_deg |
| `current.wave_period` | current_wave_period_s |
| `hourly.time[i]` | forecast_time_utc |
| computed: `hourly.time[i]` minus the sample's hour | lead_time_h |
| `hourly.wave_height[i]` | forecast_wave_height_m |

## 6. Expected size

Assumption: about 70 days of automatic collection (with `cron`, from the coming weeks until the end of the semester), one sample per hour, so 24 x 70 = **1,680 samples**.

- **raw/ folder:** each sample is 2,212 bytes (measured on our 4 samples: 2,211-2,212 bytes). 1,680 x 2,212 bytes = about **3.7 MB** of data. On the disk it takes more, about **7 MB**: each small file uses at least one 4 KB block, and there are 70 date folders.
- **dataset.csv:** 72 rows per sample, so 1,680 x 72 = 120,960 rows. A row is about 71 bytes (measured on rows built from our samples), so about **8.6 MB**. The CSV is bigger than the raw data because the "current" values repeat in all 72 rows, and each row has two timestamps.

## 7. Use of AI

This file was written with help from Claude. Our first prompt: We got an assignment in our IT course, and I'd like your help understanding what I need to do step-by-step. I'm going to start working on it myself and send you screenshots along the way—I'd like you to act as a sort of teaching assistant (TA) to help me see if I'm on the right track or not.
