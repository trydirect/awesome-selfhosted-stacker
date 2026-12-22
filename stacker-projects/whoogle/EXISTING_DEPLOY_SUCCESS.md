# whoogle — Existing Server Deploy Success (re-test campaign, round 3)

**Date:** 2026-12-22
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign test server, cpx22)
**Deployment:** #1647
**Template:** stacker.yml (image `benbusby/whoogle-search:0.8.4`, host port 5001→5000)

## Verification

| Check | Result |
|---|---|
| `stacker status` | ✓ #1647 — completed |
| `docker ps` (server) | `project-app-1 Up (healthy)` on `5001->5000`, statuspanel on 5000 — no port collision |
| `curl :5001/` (external) | **401** — expected: `WHOOGLE_USER` basic-auth gate responds |

The historical statuspanel/whoogle 5000-collision is resolved by the
template's host-port remap. (Authenticated interaction not exercised —
the password is a generated secret and secrets are not placed in argv.)
