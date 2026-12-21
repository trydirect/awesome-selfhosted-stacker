# bolt.diy — known issues

## Limitations (not bugs)

- Upstream `ghcr.io/stackblitz-labs/bolt.diy` publishes only `latest` and
  commit-SHA tags — release tags (e.g. `v0.0.11`) are **pruned** upstream
  (verified 2026-12-21: `v0.0.11` missing from the 100-tag list). The
  template therefore pins `latest`, breaking the repo pin convention by
  upstream necessity.

## Fixed — removed from this log per re-test campaign 2026-12-21 (round 2)

- **Upstream image crash-loop `vite: not found`** (2026-10-16) — fixed
  upstream in newer builds: re-tested 2026-12-21 with the current `latest`,
  `project-app-1 Up (healthy)`, external `:5173` → 200 (deployment #1642).
  The original pin `v0.0.11` no longer exists in the registry — see the
  limitation above. See `EXISTING_DEPLOY_SUCCESS.md`.
