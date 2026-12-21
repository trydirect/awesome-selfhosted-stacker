# open-webui — BUGS

## Fixed — removed from this log per re-test campaign 2026-12-21 (round 2)

- **`app.dockerfile` references nonexistent file** (2026-10-09) — fixed
  before this campaign: the template is image-based now
  (`ghcr.io/open-webui/open-webui:v0.3.32`, tag verified present).
  Re-tested 2026-12-21: deployment #1640 completed first try, container
  healthy, external `:3000` → 200. See `EXISTING_DEPLOY_SUCCESS.md`.
