# IT Fundamentals Project

- Liam Shaar
- Ori Gat

https://github.com/liamshaar/it_project_liam_ori

## What broke and how we handled it

### Week 7 — moving collection to the course server (2026-12-04)
- **Outdated local copy:** `bin/collect.sh` was missing in one partner's clone.
  Diagnosis: `cat bin/collect.sh` failed with "No such file". Cause: the script
  was pushed from the other machine. Fix: `git pull` before `rsync`.
- **Server clock is not UTC:** `date` on the server shows IST (UTC+2), while the
  contract requires UTC file names. No change was needed, because `collect.sh`
  already uses `date -u`. Verified: the cron run at 16:00 IST wrote `1400.json`.
- **Cron setup:** `0 * * * *` runs `collect.sh` every hour; output and errors go
  to `~/collect.log` (outside the repo) so failures can be diagnosed later.
- **No access to system logs:** `grep CRON /var/log/syslog` gave "Permission
  denied" (no admin rights), so we verify runs by the files in `raw/` and by
  `~/collect.log` instead.
- **Known risk (not fixed yet):** if `curl` fails mid-download, a partial file
  could be written to `raw/`. To be handled in a later week.
