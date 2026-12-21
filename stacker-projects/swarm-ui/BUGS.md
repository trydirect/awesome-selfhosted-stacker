# swarm-ui — BUGS

## [BUG] `.env.example` omits every deploy variable the template needs

**Date:** 2026-12-21
**Severity:** Medium (first deploy dies at step `validate`)
**Status:** fixed for `.env`/`.env.example` in this campaign; template
itself unchanged.

`stacker.yml` `deploy:` block references `${EXISTING_SERVER_HOST}`,
`${EXISTING_SERVER_USER}`, `${BASE_PATH}`, `${HETZNER_REGION}`,
`${HETZNER_SERVER_TYPE}` — none of them are declared in `.env.example`, so
a first deploy fails with `Environment variable not found: $<NAME>` (one
per run, at step `validate`). Fixed by declaring all five in `.env.example`
(and populating `.env`). The empty-var class bug from the waha entry
applies when the key exists but is empty.

## Limitations (not bugs)

- Upstream `mchaker/swarmui` publishes **only** a `:latest` tag (amd64) —
  no version pin is possible; violates the repo pin convention by upstream
  necessity.

## Fixed — removed from this log per re-test campaign 2026-12-21 (round 2)

- **"Broken template: no app source / no image"** (2026-10-09) — fixed
  before the campaign (template is image-based: `mchaker/swarmui:latest`,
  port 7801, `swarm_data`/`swarm_backend` volumes). Re-tested 2026-12-21:
  deployment #1641 completed (via `--from validate` resume), external
  `:7801` → 200. See `EXISTING_DEPLOY_SUCCESS.md`.
