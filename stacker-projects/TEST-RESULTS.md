# Stacker Project Test Results

| Stack | Status | Port | Tested At | Notes |
|-------|--------|------|-----------|-------|
| ArchiveBox | deployed | - | before | pre-existing |
| hermes-agent | deployed | - | before | pre-existing |
| tautulli | pending | 8181 | - | |
| nocodb | pending | 8080 | - | has postgres + generate-secrets |
| navidrome | pending | 4533 | - | |
| metube | pending | 8081 | - | |
| meilisearch | pending | 7700 | - | has generate-secrets |
| kavita | pending | 5000 | - | |
| infisical | pending | 8080 | - | has postgres + generate-secrets, pinned image |
| hanko | pending | 8000 | - | has postgres + generate-secrets |
| grafana | pending | 3000 | - | has generate-secrets |
| grocy | pending | 9283 | - | |
| glances | pending | 61208 | - | privileged, docker.sock |

---

## Re-test campaign 2026-12-21 (CLI 0.3.12 / 5fd9094)

Goal: re-run previously tested deployments against the recent fixes; where a
BUGS.md entry no longer reproduces — remove it and write/update SUCCESS.md.
One test server (cpx22) created by the first deployment (`--force-new`), then
`stacker destroy -y` + reinstall of the next stack via `--target server`
(SSH key `EXISTING_SERVER_KEY` from root `.env` = `server-556_ed25519`).
Hard bugs: fix the template first, then continue down the list.

| # | Stack | Status | Notes |
|---|-------|--------|-------|
| 1 | bunkerweb | ✅ done 2026-12-21 | test server 46.224.34.63 (cpx22) created; app verified (final 200 at /setup); firewall-list bug FIXED (entry removed); 6379-rule + stale-status + --force-rebuild entries kept (re-check notes added) |
| 2 | waha | ✅ done 2026-12-21 | #1633 on test server; app green (200/200/401, healthy); both old bugs STILL REPRODUCE (entries kept); NEW bug: auto-firewall missed port 3000 on server-target deploy (fixed manually, logged) |
| 3 | floci | ✅ done 2026-12-21 | 3 hard bugs FIXED first (DNS→app, network→${FLOCI_DOCKER_NETWORK}, healthcheck dropped) + public_ports 4500; #1634 verified: healthy, in-network app:4566→200, external 200/200 |
| 4 | librebooking | ✅ done 2026-12-21 | ghcr bug obsolete (Hub image); 3 hard bugs FIXED (nonexistent tag 7.1.0→8.0.0 via new image preflight, port 8080:8080, LB_* env names) + installer gate; #1638 verified: /Web/install 200 (wizard, gated) |
| 5 | ai-automation-workflows | ✅ done 2026-12-21 | disk-full transient GONE: #1639 first-shot success (6 containers incl. platform NPM); flowise/n8n/ollama/qdrant all 200 |

### Campaign result 2026-12-21 — 5/5 stacks re-tested

Bugs fixed and removed from BUGS.md: bunkerweb 4 entries (firewall-list,
POSTGRES_DB contract, template contract, #1420 blocked), librebooking 4
(ghcr rate-limit obsolete, bad tag 7.1.0→8.0.0, port map, LB_* env names),
floci 3 (curl healthcheck, DNS, network) + public_ports 4500,
ai-automation-workflows 1 (disk-full transient). Kept (still reproduce or
unverifiable): bunkerweb local-port-7000 / stale-status / auto-firewall-6379
/ --force-rebuild, waha empty-BASE_PATH + project-scoped-keys + NEW
auto-firewall-misses-ports-on-server-redeploy.

New CLI observations (0.3.12): image preflight at step `generate` (catches
nonexistent tags!), step-resume `stacker deploy --from <step>`,
`stacker destroy` is local-only (remote cleanup prints the ssh/docker
command instead), `stacker ssh-key upload` refuses while a managed key is
active.

`--from <STEP>` **tested 2026-12-21** (not just observed): steps are
validate|generate|pre-build|deploy|post-deploy; `--from deploy` resumes at
that step and re-fails deterministically when flags are repeated — but it
does NOT carry the failed attempt's flags (resume without flags silently
switched to the stacker.yml default target and the lock's stale server).
Semantics recorded in SKILL.md §15.
