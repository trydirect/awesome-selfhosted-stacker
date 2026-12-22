# shlink — BUGS

## [MINOR] Cloud auto-firewall opens ports bound to `127.0.0.1` on the container

Same class as the bunkerweb `6379` finding (see ../bunkerweb/BUGS.md):
the auto-firewall derives rules from every compose port regardless of bind
restrictions. Re-confirmed class-level 2026-12-21 on bunkerweb; kept.

## Fixed / obsolete — re-test campaign 2026-12-22 (round 3)

- **`${VAR:-default}` substitution not supported** (SKILL.md §8) — stale:
  the template no longer uses `:-` syntax (verified by grep 2026-12-22).
- **[BLOCKED] shared-host port conflict** (old `46.224.127.228` era) —
  obsolete: dedicated campaign server.

## New findings (2026-12-22)

- **`proxy: caddy` double-ownership collision (2nd stack in a row, after
  miniflux)**: the synthesized proxy service wants 80/443 which the
  platform-managed nginx-proxy-manager already holds → `paused
  [port_conflict]` — the SKILL.md §10 regression, live and common for any
  template with a `proxy:` block on a host with the platform proxy. The
  §10 workaround (`proxy: type: none`) applied. NOTE the pause happens
  AFTER the app containers start (shlink was already serving 404 on
  `/` while the deployment was "paused").
- **postgres host publish `127.0.0.1:5432` removed** — same collision with
  the platform DB as miniflux (app uses the compose network anyway).
- **shlink 5.x health route is `/rest/v3/health`** (not `/rest-health`);
  root `/` returning 404 is normal API behavior.
- Image pin tightened `shlinkio/shlink:5` → `5.2.1`.
