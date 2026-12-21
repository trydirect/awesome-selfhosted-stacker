# ai-mcp-app-builder — Existing Server Deploy Success (re-test campaign, round 2)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployments:** #1645 (served 200, healthcheck falsely failing), **#1646 — verified**
**Template:** stacker.yml (healthcheck fixed `localhost` → `127.0.0.1`, see BUGS.md)

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1646 — completed |
| `docker ps` (server) | `project-app-1 Up (healthy)` |
| `curl :3000/` (external) | **200** |

The Git-LFS upstream breakage is sidestepped by the pre-built
`optimum/ai-mcp-app-builder:1.0.0` image and no longer affects deploys.
