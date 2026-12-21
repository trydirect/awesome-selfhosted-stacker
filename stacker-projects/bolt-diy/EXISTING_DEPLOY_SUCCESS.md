# bolt-diy — Existing Server Deploy Success (re-test campaign, round 2)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployment:** #1642
**Template:** stacker.yml (image moved to `ghcr.io/stackblitz-labs/bolt.diy:latest` —
`v0.0.11` was pruned upstream)

## Commands

```bash
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
stacker cloud firewall add --public-ports 5173/tcp --server-id 997
```

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1642 — completed |
| `docker ps` (server) | `project-app-1 Up (healthy)` — no crash-loop |
| `curl :5173/` (external) | **200** |

The 2026-10-16 upstream `vite: not found` crash-loop is gone in current
builds; the stack runs healthy.
