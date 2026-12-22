# writefreely — BUGS

## Re-test campaign 2026-12-22 (round 3) — deploy works; template needed a real rework

Both historical entries are stale: the template is image-based now
(`app.dockerfile`-related normalizer bug moot) and the "server leg blocked
by design" constraint is gone (public ghcr image). Getting a server deploy
GREEN required the following fixes and produced reusable knowledge:

1. **Image source moved**: Hub `writeas/writefreely` is stale at 0.12; the
   release line lives at `ghcr.io/writefreely/writefreely` (v0.17.3 pinned).
   The old pin `0.15.0` does not exist anywhere as `writeas/...` (caught by
   the 0.3.12 image preflight).
2. **`command` does NOT override ENTRYPOINT** — the image's entrypoint is
   the writefreely binary itself, so `command: "sh …"` became *arguments*
   to it. No `app.entrypoint` knob exists in the generator.
3. **Config**: the binary reads `./cfg.ini` (cwd `/go`) and has no env
   support. Fix: `generate-secrets.sh` composes `config.ini` (miniflux DSN
   pattern) and it is bind-mounted at `/go/config.ini:ro`.
4. **`keys_parent_dir` is a PARENT dir** (keys land at `<parent>/keys`):
   `= /data` → `/data/keys` (the doubled `/data/keys/keys` error taught
   this).
5. **Volume permissions**: named volume `/data` initializes root:root
   while the image runs as `uid=2(daemon)` → `mkdir /data/keys: permission
   denied`. Fix: an `alpine:3.20` init service (`wf-perms`) runs
   `mkdir -p /data/keys && chown -R 2:2 /data` — alpine has no ENTRYPOINT,
   so `command` works there as a real command.
6. **Init sequence is real**: `keys generate` + `db init` are required
   before `serve` (serve starts without schema but logs
   `Unable to read migrations version`; keys errors are fatal). Encoded as
   one-shot `wf-init-keys`/`wf-init-db` services + `depends_on`.
7. **Generator limitation**: `restart: unless-stopped` is applied to
   services even without published ports → one-shot init services loop
   forever (harmless idempotent loops, but noise; no `restart:` knob in the
   generator — feature gap).
8. **Empty-instance behavior**: until `writefreely user create --admin`
   (interactive CLI step — the writefreely first-run ritual) the instance
   answers **404 on every path** (/, /admin), including to the in-template
   Wget healthcheck → container shows `(unhealthy)` until the first user
   exists. Not a template bug.
9. MySQL volume left from a pre-rotation deploy caused
   `Access denied for user 'writefreely'` (SKILL.md §8 volume-collision
   class: stale volume + rotated password) — `docker compose down
   --volumes` between runs fixed it.
