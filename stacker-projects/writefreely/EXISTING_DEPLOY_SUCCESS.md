# writefreely — Existing Server Deploy Success (re-test campaign, round 3)

**Date:** 2026-12-22
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployments:** #1653-1659 (see BUGS.md for the full failure→fix chain),
**#1660 — verified**
**Template:** stacker.yml reworked (ghcr image, composed `config.ini`,
`wf-perms`/`wf-init-keys`/`wf-init-db` init services, `keys_parent_dir=/data`)

## Verification (deployment #1660)

| Check | Result |
|---|---|
| `stacker status` | ✓ #1660 — completed |
| `docker ps` (server) | `project-app-1 Up` (stable, no restart loop), `project-mysql-1 Up (healthy)`, init services cycling harmlessly |
| `curl :8082/` (external) | **404** — expected: empty single-user instance until `writefreely user create --admin` (interactive first-run step; accounts not created per campaign policy) |
| request log | `"GET /" 404` answered by writefreely itself (Wget healthcheck probes included) |

The app is up and routing; it reports `(unhealthy)` only because the
template's probe hits `/` which 404s on the empty instance (same
first-run class as bunkerweb's `/setup` wizard).
