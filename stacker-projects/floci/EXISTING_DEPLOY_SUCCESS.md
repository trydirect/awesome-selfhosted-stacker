# floci — Existing Server Deploy Success (re-test campaign)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign
test server, cpx22)
**Deployment:** #1634 (project 868)
**Template:** stacker.yml with the three hard-bug fixes applied first (see
BUGS.md "Fixed" record)

## Commands

```bash
cd stacker-projects/floci
./scripts/generate-secrets.sh
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
stacker cloud firewall add --public-ports 4566/tcp --server-id 997   # auto-firewall gap (see waha BUGS.md)
stacker cloud firewall add --public-ports 4500/tcp --server-id 997
```

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1634 — completed |
| `docker ps` (server) | `project-app-1 Up (healthy)`, `project-floci-ui-1 Up` |
| env single-key reads | `FLOCI_SERVICES_DOCKER_NETWORK=project_app-network`, `FLOCI_BASE_URL=http://app:4566`, `FLOCI_HOSTNAME=app` |
| `getent hosts app` (app + UI containers) | resolves (172.20.0.5) — the old `floci` name was UNRESOLVED |
| in-network probe (`curlimages/curl` on `project_app-network`) | `http://app:4566/_floci/health` → **200** |
| `curl :4566/_floci/health` (external) | **200** |
| `curl :4500/` (external, UI) | **200** |

The UI→API path that was broken in the 2026-11 local/cloud runs is now
proven end to end; container health is green (curl-based healthcheck removed).
