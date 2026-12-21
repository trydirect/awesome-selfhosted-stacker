# waha — Existing Server Deploy Success (re-test campaign)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign
test server, cpx22, created by the bunkerweb deployment #1632)
**Deployment:** #1633 (project 867, hash
`deployment_e25fa981-8503-448a-81aa-2c807b777ac4`)

## Commands

```bash
cd stacker-projects/waha
./scripts/generate-secrets.sh
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
# ports were closed by the previous stack's firewall rules (see BUGS.md):
stacker cloud firewall add --public-ports 3000/tcp --server-id 997
```

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1633 — completed |
| `stacker agent status --deployment <hash>` (pinned) | ● online; `project-app-1` |
| `docker ps` (server) | `project-app-1 Up (healthy)` |
| `curl :3000/ping` | **200** |
| `curl :3000/health` | **200** |
| `curl :3000/api/sessions` (no key) | **401** — auth enforced |

Notes:
- Positive API check with `X-Api-Key` skipped this run (secrets discipline:
  the key value is not placed in argv); the 401 side proves enforcement and
  the positive path was verified 2026-11-02.
- The SSH key named in root `.env` (`EXISTING_SERVER_KEY` =
  `server-556_ed25519`) could not be used: `stacker ssh-key upload` refuses
  while the server has an active managed key ("Delete it first to upload a
  new one") and keys are never deleted here. Used the authorized
  `stacker-project-test` key instead (path resolved from `.env` `BASE_PATH`).
- **New finding:** the auto-firewall did NOT add port 3000 on this
  `--target server` deploy over a server with an existing Stacker-managed
  firewall (still had bunkerweb's rules) — external checks were 000 until
  `stacker cloud firewall add --public-ports 3000/tcp`. Logged in BUGS.md.
