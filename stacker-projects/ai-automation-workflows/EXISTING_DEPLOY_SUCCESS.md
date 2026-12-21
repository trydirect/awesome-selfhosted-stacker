# ai-automation-workflows — Existing Server Deploy Success (re-test campaign)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign
test server, cpx22)
**Deployment:** #1639 (project `ai-workflows-v2`, id=870)
**Template:** stacker.yml (size changed `cpx32` → `cpx22` for the test run,
per campaign config)

## Commands

```bash
cd stacker-projects/ai-automation-workflows
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
stacker cloud firewall add --public-ports 3001/tcp --server-id 997   # auto-firewall gap (waha BUGS.md)
stacker cloud firewall add --public-ports 5679/tcp --server-id 997
stacker cloud firewall add --public-ports 11435/tcp --server-id 997
stacker cloud firewall add --public-ports 6333/tcp --server-id 997
```

## Verification (deployment #1639)

| Check | Result |
|---|---|
| `stacker status` | ✓ #1639 — completed |
| `docker ps` (server) | `project-app-1` (flowise), `project-ai-workflows-n8n-1`, `project-ai-workflows-db-1 (healthy)`, `project-ai-workflows-redis-1 (healthy)`, `project-ai-workflows-ollama-1` + platform `nginx-proxy-manager` |
| `curl :3001/` (flowise) | **200** |
| `curl :5679/` (n8n) | **200** |
| `curl :11435/api/version` (ollama) | **200** |
| `curl :6333/readyz` (qdrant) | **200** |

The 2026-10-09 `internal_error` (disk full on a 2 GB/38 GB server) did not
reproduce: on cpx22 with a clean server the full 6-container stack deployed
on the first attempt. The platform-managed `nginx-proxy-manager` (template's
`proxy:` block) deployed alongside on 80/81/443.
