# swarm-ui — Existing Server Deploy Success (re-test campaign, round 2)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployment:** #1641 — completed via the `--from` resume path (see below)

## Commands

```bash
# attempt 1 — failed at step 'validate' (missing $EXISTING_SERVER_USER)
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
# after filling the template's undeclared .env vars (BUGS.md):
stacker deploy --from validate --target server --server-host 46.224.34.63 \
  --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
stacker cloud firewall add --public-ports 7801/tcp --server-id 997
```

## `stacker deploy --from` exercised in anger (first real-workflow use)

The first run failed at `validate` (`Environment variable not found:
$EXISTING_SERVER_HOST`). `stacker deploy --from validate` **with the flags
repeated** re-ran the pipeline from that step and progressed to the next
missing var (`$EXISTING_SERVER_USER`), then — after the vars were fixed —
completed the full pipeline (deployment #1641) starting at `validate`.
This confirms SKILL.md §15: resume works per-step and is repeatable, but
the "continue with:" hint's bare command would NOT have carried
`--target server --server-host … --server-ssh-key …`.

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1641 — completed |
| `docker ps` (server) | `project-app-1 Up` |
| `curl :7801/` (external) | **200** |
