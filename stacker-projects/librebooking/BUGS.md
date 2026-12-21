# librebooking — BUGS

## Fixed — removed from this log per re-test campaign 2026-12-21

- **ghcr.io anonymous pull denied (rate limit)** (2026-10-09) — obsolete:
  the image moved to Docker Hub (`librebooking/librebooking`), where pulls
  succeed. (The interim pin `7.1.0` referenced a tag that does not exist —
  caught by the 0.3.12 image preflight; corrected to `8.0.0`.)
- **Wrong container port mapping** (`8080:80` vs the image's 8080) — fixed
  2026-12-21, verified (in-network `app:8080` → 301, external 200).
- **DB env names** (`DB_*` instead of the image's `LB_DATABASE_*`) — caused
  `DatabaseConnectionException: Connection refused`; fixed 2026-12-21.
- Missing installer gate — `LB_INSTALL_PASSWORD` (generated) added.

Full details and evidence: `EXISTING_DEPLOY_SUCCESS.md`.
