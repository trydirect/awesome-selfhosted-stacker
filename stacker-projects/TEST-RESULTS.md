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

---

## Re-test campaign round 2 — 2026-12-21 (same server 46.224.34.63)

Queue: open-webui (fix broken dockerfile→image), swarm-ui (retry),
bolt-diy (retry upstream image), apitable (retry upstream liquibase),
ai-mcp-app-builder (LFS build). Also exercising `stacker deploy --from`
on real step failures (flags must be repeated — SKILL.md §15).

| # | Stack | Status | Notes |
|---|-------|--------|-------|
| 6 | open-webui | ✅ done 2026-12-21 | dockerfile bug already fixed (image-based now); #1640 first-shot: healthy, ext 200 |
| 7 | swarm-ui | ✅ done 2026-12-21 | old "no image" bug already fixed; NEW: .env.example omits 5 deploy vars (fixed); #1641 completed via `--from validate` resume — first real-workflow --from test! ext 200 |
| 8 | bolt-diy | ✅ done 2026-12-21 | upstream vite crash FIXED in new builds; v0.0.11 pruned upstream→latest (limitation noted); #1642 healthy, ext 200 |
| 9 | apitable | ❌ still BLOCKED 2026-12-21 | liquibase SQL bug reproduces on newest v1.14.0-beta_2031 (un-substituted -DDB_ENGINE placeholder); entry updated, no success file |
| 10 | ai-mcp-app-builder | ✅ done 2026-12-21 | LFS workaround verified (pre-built image, ext 200); NEW lesson: healthcheck `localhost`→::1 refused vs IPv4-only listener — fixed to 127.0.0.1, healthy on #1646 |

### Round 2 result — 10/10 cumulative

open-webui, swarm-ui, bolt-diy, ai-mcp-app-builder: ✅ verified
(4 success files). apitable: ❌ still BLOCKED upstream (liquibase SQL bug
reproduces on newest v1.14.0-beta_2031 — un-substituted `-DDB_ENGINE`
placeholder; infra deploys fine). `--from` exercised in anger on swarm-ui
(three validate-step resumes with repeated flags → #1641 completed through
the full pipeline from step `validate`).

Cross-cutting lesson (floci class + new): container healthchecks must use
tools that exist in the image AND explicit `127.0.0.1` when the listener is
IPv4-only (`localhost` prefers `::1` via glibc sorting → refused).

Correction to round 1: the remote runtime layout is still the shared
`/home/trydirect/project` (verified by cleanup on the server); the
`$HOME/stacker/<name>` path seen in the --from test is only the CLI's
upload staging — stacker#240's shared-path behavior NOT fixed.

Marketing note (2026-12-21): the `--from <STEP>` resume — proven in the
field on swarm-ui (#1641, three resumes from `validate`) — is a marketing
hook; brief written to
`~/work/try.direct/config/marketing/deploy-from-step-resume-hook.md` (headline
options + proof points + the flags-inheritance caveat).

---

## Re-test campaign round 3 — 2026-12-22 (same server 46.224.34.63)

Queue (data-driven from remaining open BUGS entries, light→heavy):
whoogle(1 entry), miniflux(2), shlink(2), writefreely(1), hanko(4).
Quota watch: Free plan ~20 deploys/month — Dec usage is near the cap
(failed attempts count); if a quota error appears, the round pauses.

Incident note (2026-12-22): debugging `generate-secrets.sh` with `bash -x`
printed a secret value (writefreely `ADMIN_PASSWORD`, likely `DB_PASSWORD`
too) into the terminal. Reported to Vasili per protocol; both values
rotated immediately (regenerated, never displayed). `bash -x` is banned
for scripts that read `.env`.

| # | Stack | Status | Notes |
|---|-------|--------|-------|
| 11 | whoogle | ✅ done 2026-12-22 | 5000-conflict already fixed (5001:5000); #1647 healthy, ext 401 = auth gate working |
| 12 | miniflux | ✅ done 2026-12-22 | 5 попыток / 4 причины: port_conflict (классифицирован! postgres publish + caddy-proxy double-ownership), пустой DATABASE_URL passthrough (класс nocodb) → фиксы; #1651 ext 200 |
| 13 | shlink | ✅ done 2026-12-22 | proxy:caddy-коллизия (2-й стэк! обход: proxy none), postgres publish убран, пин 5.2.1; #1653: /rest/v3/health 200 |
| 14 | writefreely | ✅ done 2026-12-22 | 9 деплоев / 9 находок: ghcr-образ, ENTRYPOINT≠command, config.ini-mount, keys_parent_dir=parent, права тома (alpine wf-perms), init-цепочка keys+db, лупы restart на one-shot, 404=пустой инстанс, stale-volume коллизия. #1660 зелёный |
| 15 | hanko | ✅ done 2026-12-22 | 5 деплоев: ghcr-тег не существовал (префлайт НЕ поймал — гэп покрытия!), схема secrets.keys, миграции через hanko-migrate-сервис, volume-коллизия при ротации (3-й раз); #1665 ext 200 |

### Round 3 result — 15/15 cumulative

whoogle/miniflux/shlink/writefreely/hanko: ✅ verified (5 success files).
writefreely = the marathon (9 deploys, 9 findings); hanko = 5 deploys.

Cross-cutting rules learned this round:
- compose `command` = ARGS to an existing ENTRYPOINT (writefreely/hanko
  binaries); a real command needs an image WITHOUT an entrypoint (the
  alpine `wf-perms` trick).
- One-shot init services + `depends_on` + app `restart` self-healing is the
  working multi-step-init pattern (generator has no restart/user knobs —
  one-shots loop harmlessly).
- Named volumes initialize root:root while images often run as non-root →
  explicit chown init needed.
- ALWAYS `docker compose down --volumes` after rotating DB passwords
  mid-stack (stale-volume auth failures — 3 occurrences).
- Image preflight coverage is registry-inconsistent (docker.io yes,
  ghcr no).

Secrets incidents (2026-12-22, three in one day): (1) `bash -x` on
generate-secrets printed writefreely ADMIN/DB_PASSWORD; (2) `docker compose
config` printed hanko DB_PASSWORD/SECRETS_DEFAULT; (3) `cat config.yaml`
printed hanko DB_PASSWORD/SECRETS_DEFAULT (embedded values — a names-only
grep is NOT a safe check). All rotated immediately, values never reused.
Banned outputs: `docker compose config`, `docker inspect` Config.Env, bulk
printenv/env, `bash -x` on .env readers, and any full-content print of
files that can embed secret VALUES (config.yaml-class). Safe: key names
only (awk -F: field 1), grep -c, structure checks.
