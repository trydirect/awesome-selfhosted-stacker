# bunkerweb — known issues

## [BLOCKED] Local deploy: port 7000 conflict with macOS AirPlay Receiver

**Date:** 2026-10-30
**CLI:** stacker 0.3.4 (6123cee)

Steps to reproduce:
1. `cd stacker-projects/bunkerweb`
2. `stacker deploy --target local`

Expected behaviour:
Container ports 80/443/7000 bind on the host (stacker.yml `app.ports`).

Actual behaviour:
Stacker refused before deploying — its port-conflict validation fired:

```
  ✗ Deployment to local failed: Host port conflict detected before deploy:
  • port 7000 (service 'app') is already allocated on this host — find the owner with: lsof -nP -iTCP:7000 -sTCP:LISTEN
```

`lsof -nP -iTCP:7000 -sTCP:LISTEN` → `ControlCe 805 ... TCP *:7000 (LISTEN)`
(macOS AirPlay Receiver binds *:7000 on this test host).

This is stacker's port-conflict validation working correctly, not a CLI bug —
same pattern as the `[BLOCKED]` entry in `../healthchecks/BUGS.md` (port 8000).
Freeing 7000 requires disabling the host's AirPlay Receiver (system settings
change) or editing the fixture's `stacker.yml` port mapping — neither done
without explicit approval. Skipped local deploy; cloud/existing-server phases
cover the stack where 80/443/7000 are free.

## [BUG] Stale deployment state: `stacker status` reports "completed" for a deleted server

**Date:** 2026-10-30
**Severity:** High (verification lies; deployment appears healthy when the
server is gone)
**Re-check 2026-12-21 (0.3.12):** not re-testable in this pass — re-testing
needs a deleted server, and servers are never deleted here. Entry kept.

Steps to reproduce:
1. `cd stacker-projects/bunkerweb` (cloud deployment #1420 from 2026-10-23,
   server `bunkerweb-cd58` @ 78.47.139.250, recorded in
   `.stacker/deployment-cloud.lock`)
2. `stacker status`

Expected behaviour:
Status reflects reality — or at minimum warns that the server is unreachable
/gone before printing "Deployment complete".

Actual behaviour:
`stacker status` prints `✓ Deployment #1420 — status: completed` with full
server details (name, IP, emergency SSH key) for a server that **no longer
exists**:

```
$ curl -H "Authorization: Bearer $CLOUD_API_TOKEN" \
    https://api.hetzner.cloud/v1/servers/896
{"error":{"code":"not_found","message":"server not found"}}
```

Supporting evidence:
- `ping 78.47.139.250` → 100% packet loss; TCP 22/80/443/7000 all time out.
- `stacker agent status` → `Agent: ○ offline`, heartbeat 2026-10-26, all
  containers `? unknown` — reported without explaining the server is gone.
- `stacker logs --service app` → queued forever, then "timed out (last
  status: queued)" — the agent on the dead server never picks it up.
- `stacker deployment events` → only one event ("Deployment complete"),
  no `✓ Your SSH key authorized` line, so SSH verification is impossible.

Note: this session did not delete anything (repo rule: never delete
servers); the server vanished between 2026-10-23 and 2026-10-28. Stacker
needs a server-liveness/reconciliation check (or at least surface provider
`not_found` when serving status) — current state misleads the whole
verification checklist (SKILL.md §11).

## [BUG] Auto-firewall publishes loopback-bound ports to 0.0.0.0/0

**Date:** 2026-10-30
**Severity:** Medium (defense-in-depth; not directly exploitable here)
**Re-check 2026-12-21 (0.3.12):** **still reproduces** — firewall
`frw-bunkerweb-aqrs63hf` on server 997 again contains
`- in 6379/tcp from 0.0.0.0/0` for the redis service bound to `127.0.0.1`.
(New in this pass: rules are now labelled, e.g. `443/udp ... (Stacker
managed rule)`.)

Steps to reproduce:
1. Deploy bunkerweb with `deploy.cloud.public_ports: [80, 443, 7000]` and a
   service binding redis as `127.0.0.1:6379:6379`.
2. `stacker cloud firewall list --server-id <id>`

Expected behaviour:
Firewall rules only for genuinely public ports (80/443/7000/22).

Actual behaviour:
```
Rules:
- in 7000/tcp from 0.0.0.0/0
- in 80/tcp from 0.0.0.0/0
- in 6379/tcp from 0.0.0.0/0      <- redis, explicitly bound to 127.0.0.1
- in 443/tcp from 0.0.0.0/0
- in 22/tcp from 0.0.0.0/0
- in 443/udp from 0.0.0.0/0 (Stacker managed rule)
```
The auto-firewall derives rules from every compose port, ignoring the
`127.0.0.1:` bind restriction. Redis is unreachable in practice (docker-proxy
is bound to loopback), but the provider firewall should not open it anyway.

## [BUG] `--force-rebuild` on cloud target provisions a NEW server; reuse needs `--server`

**Date:** 2026-10-30
**Severity:** Medium (unexpected cost/side effects; doc mismatch)
**Re-check 2026-12-21 (0.3.12):** not re-verified (would provision a server);
the 0.3.9+ server pre-check and `--force-new` semantics suggest this is fixed
(SKILL.md §13.5, 2026-11-18 case study) — entry kept until proven.

Steps to reproduce:
1. A cloud deployment exists with `.stacker/deployment-cloud.lock`
   (server `bunkerweb-202d` @ 78.47.139.250).
2. `stacker deploy --target cloud --key htz-0 --force-rebuild`

Expected behaviour:
Per SKILL.md §15 the existing locked server is reused.

Actual behaviour:
Deployment #1521 provisioned a **new** server (`bunkerweb-070d` @
178.105.245.203) — phase log went straight to "Creating server
infrastructure". Reuse only happened when passing the server name
explicitly:

```
stacker deploy --target cloud --key htz-0 --server bunkerweb-070d --force-rebuild
# → "Looking up server 'bunkerweb-070d'... Found server ... (id=944)"
# → "Connecting server ..." (no infrastructure creation)
```

Either the CLI should honour the lock by default on redeploy, or SKILL.md §15
must document `--server <NAME>` as mandatory for reuse. As is, every
"redeploy" silently burns a new Hetzner server (and per repo policy servers
are never deleted).

---

## Fixed — removed from this log per re-test campaign 2026-12-21

- `stacker cloud firewall list` failing with `Failed to configure cloud
  firewall` on a read command — **fixed, re-verified 2026-12-21 (0.3.12)**:
  clean `Cloud firewall list for server 997 (htz)` + rules output. (The
  loopback-port rule issue above is a separate bug and remains.)
- `config_contract` exposing `POSTGRES_DB` on the `redis` service — fixed in
  the template edit of 2026-11-02 (see `CLOUD_DEPLOY_SUCCESS.md`).
- Template port/env contract mismatch (data-plane-only image, `API_HOST`/
  `API_PORT` no-ops, curl healthcheck) — fixed 2026-11-02: image switched to
  `bunkerity/bunkerweb-all-in-one:1.6.17`, official ports/healthcheck; verified
  again 2026-12-21 (deployment #1632, final `HTTP 200` at
  `https://46.224.34.63/setup`).
- `[BLOCKED] Cloud deploy #1420 verification: app unreachable` — resolved by
  the 2026-11-02 redeploys; historical.
