# hanko — Existing Server Deploy Success (re-test campaign, round 3)

**Date:** 2026-12-22
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployments:** #1661 (missing ghcr tag → `paused [internal_error]`),
#1662 (config schema drift), #1663 (stale DB volume after rotation),
**#1665 — verified**
**Template fixes:** image `:latest` (no versioned tags upstream),
`secrets.keys` schema in generated `config.yaml`, `hanko-migrate`
one-shot service (real migrations instead of the stub hook).

## Verification (deployment #1665)

| Check | Result |
|---|---|
| `stacker status` | ✓ #1665 — completed |
| `docker ps` (server) | `project-app-1 Up` (stable), `project-hanko-db-1 Up (healthy)`, `project-hanko-migrate-1` one-shot cycling (accepted pattern) |
| `curl :8002/` (external) | **200** |

The auth stack serves; migrations run on every deploy via `hanko-migrate`.
Full failure→fix chain in `BUGS.md`.
