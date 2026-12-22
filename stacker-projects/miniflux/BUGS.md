# miniflux — BUGS

## Fixed — removed/resolved per re-test campaign 2026-12-22 (round 3)

- **`${ADMIN_PASSWORD}` never defined/generated** — fixed before the
  campaign: `generate-secrets.sh` generates it, `.env.example` declares it,
  `CREATE_ADMIN: "1"` wiring intact. Verified 2026-12-22 (deployment #1651).
- **[BLOCKED] shared-host port conflict** (the old `46.224.127.228` era) —
  obsolete: the campaign uses a dedicated server where the only occupancy
  is the platform sidecar set.

## New findings from the re-test (2026-12-22)

1. **Platform improvement**: port conflicts are now classified —
   `paused [port_conflict]` with an actionable message ("A port this stack
   needs is already in use on the target host … e.g. statuspanel"). The old
   generic `internal_error`/`rc: 42` mystery (SKILL.md §10/#241) is named.
   Caveat: the message does not say WHICH port.
2. **`proxy: caddy` synthesizes 80/443 into the project compose** → collides
   with the platform-managed nginx-proxy-manager already on 80/81/443 —
   the SKILL.md §10 double-ownership regression, confirmed live. Workaround
   applied per SKILL.md: `proxy: type: none`.
3. **postgres host publish `127.0.0.1:5432` collided** with the platform
   DB's docker-proxy on the same port. Removed the publish entirely — the
   app reaches postgres over the compose network (`postgres:5432`).
4. **Composed-env passthrough gotcha** (the nocodb class): the pipeline
   collapses inline env values containing `${…}` refs into
   `DATABASE_URL: ${DATABASE_URL}` passthroughs, expecting the composed
   value in `.env` — which never existed, so miniflux fell back to its
   `localhost:5432` default (`dial tcp [::1]:5432 … refused`) and
   crash-looped. Fix: `generate-secrets.sh` now composes the full
   `DATABASE_URL` from `DB_PASSWORD` into `.env` (declared in
   `.env.example`).
