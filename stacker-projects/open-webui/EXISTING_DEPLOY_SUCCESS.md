# open-webui — Existing Server Deploy Success (re-test campaign, round 2)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployment:** #1640
**Template:** stacker.yml (image `ghcr.io/open-webui/open-webui:v0.3.32`, port 3000→8080)

## Commands

```bash
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
stacker cloud firewall add --public-ports 3000/tcp --server-id 997   # auto-firewall gap (waha BUGS.md)
```

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1640 — completed (first attempt) |
| `docker ps` (server) | `project-app-1 Up (healthy)`, `project-ollama-1 Up` |
| `curl :3000/` (external) | **200** |

The historical `app.dockerfile` bug no longer applies (template is
image-based since before the campaign); first-shot success on the re-test.
