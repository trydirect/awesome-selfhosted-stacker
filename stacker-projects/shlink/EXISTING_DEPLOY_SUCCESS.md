# shlink — Existing Server Deploy Success (re-test campaign, round 3)

**Date:** 2026-12-22
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployments:** #1652 (`paused [port_conflict]` — synthesized caddy proxy vs
platform NPM), **#1653 — verified**
**Template fixes:** `proxy: type: none` (SKILL.md §10 workaround), postgres
host publish removed, image pinned `shlinkio/shlink:5.2.1`.

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1653 — completed |
| `docker ps` (server) | `project-app-1 Up`, `project-postgres-1 Up (healthy)` |
| `curl :8080/rest/v3/health` (external) | **200** (shlink 5.x health route) |
| `curl :8080/` | 404 — normal shlink API root |
