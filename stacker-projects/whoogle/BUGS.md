# BUGS.md — whoogle

## Fixed — removed from this log per re-test campaign 2026-12-22 (round 3)

- **Intrinsic port 5000 conflict with statuspanel** (2026-10-09) — fixed in
  the template before this campaign: host port remapped `5000:5000` →
  `5001:5000` (container serves Flask on 5000). Re-tested 2026-12-22:
  deployment #1647, `project-app-1 Up (healthy)` on `0.0.0.0:5001->5000`
  alongside statuspanel on 5000 — no collision; external `:5001` → 401
  (expected: the template's `WHOOGLE_USER` basic-auth gate). See
  `EXISTING_DEPLOY_SUCCESS.md`.
