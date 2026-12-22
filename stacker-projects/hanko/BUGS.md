# hanko — BUGS

## Fixed / stale — re-test campaign 2026-12-22 (round 3)

- **Migrations not run (post_deploy stub)** — FIXED properly: a one-shot
  `hanko-migrate` service runs `migrate up --config /etc/config.yaml`
  (image entrypoint is the `hanko` binary, so `command` works as args);
  `app` depends_on it. The stub hook remains but is no longer load-bearing.
- **`./config.yaml` bind resolves against `.stacker/`** — stale: the §9
  config-bundle fixes landed; the file arrives correctly on the server
  (verified: `/home/trydirect/project/config.yaml`, a real 332-byte file).
- **generate-secrets silent sed no-op** — already fixed before campaign.

## Open

- **Contract splits one DB password into two independently-generated
  fields** (marketplace-side; CLI deploys use one `${DB_PASSWORD}` for both
  app and db). Contract cleanup left for a dedicated pass.

## New findings (2026-12-22)

1. **Image pin `ghcr.io/teamhanko/hanko:v0.11.1` never existed** — upstream
   publishes no versioned release tags (only `latest`/`nightly`/`main` +
   2022 CI-noise tags; Docker Hub `teamhanko/hanko` is empty,
   `hankoio/hanko` doesn't exist). Template now pins `:latest` — pin
   convention broken by upstream necessity (same class as bolt-diy/swarm-ui).
2. **Image preflight GAP**: the 0.3.12 preflight caught a missing
   docker.io tag (librebooking) but MISSED this missing ghcr tag — the
   deploy sailed to `paused [internal_error]` and the server pull said
   `manifest unknown`. Preflight coverage is inconsistent across registries.
3. **Config schema drift** (the version-pin consequence): modern hanko
   validates `secrets: keys: [<key>]` (list, ≥16 chars) — the v0.11-era
   `secrets: default:` fails with `at least one key must be defined`.
   `generate-secrets.sh` now writes the `keys:` schema.
4. **Volume-collision on rotation (3rd occurrence in the campaign)**:
   rotating `DB_PASSWORD` while the postgres volume from the previous
   deploy is alive → `password authentication failed` (stale hash). Rule
   learned: `docker compose down --volumes` after every DB-password
   rotation mid-stack.
5. Campaign init-pattern confirmed reusable: one-shot `command`-args
   services + `depends_on` + app restart self-healing (writefreely/hanko).
