# miniflux — Existing Server Deploy Success (re-test campaign, round 3)

**Date:** 2026-12-22
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployments:** #1648/#1649 (`paused [port_conflict]` — postgres publish
and the synthesized caddy proxy), #1650 (crash-loop: empty `DATABASE_URL`
passthrough), **#1651 — verified**
**Template fixes:** image pinned `miniflux/miniflux:2.3.6` (was `:latest`),
`public_ports` 80→8080 (matched the mapping), postgres publish removed,
`proxy: none` (SKILL.md §10 workaround), `DATABASE_URL` composed in
`generate-secrets.sh`.

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1651 — completed |
| `docker ps` (server) | `project-app-1 Up` (no restart loop), `project-postgres-1 Up (healthy)` |
| `curl :8080/` (external) | **200** (login page; admin auto-created via `CREATE_ADMIN` + generated `ADMIN_PASSWORD`) |

Full failure→fix narrative: `BUGS.md` (5 attempts, 4 distinct root causes).
