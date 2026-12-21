# ai-mcp-app-builder — known issues

## [BUG] Upstream Git LFS objects are missing (404) — image assets unbuildable

**Severity:** High for source builds (Next.js build fails)
**Date:** 2026-10-20
**Status:** worked around in the template Dockerfile

### Summary
Asset PNGs in `Shubhamsaboo/awesome-llm-apps` (e.g.
`generative_ui_agents/ai-mcp-app-builder/apps/web/app/image.png`) are Git LFS
pointers whose objects **do not exist on GitHub's LFS server**:

```
[4f3988…] Object does not exist on the server: [404] Object does not exist on the server
error: failed to fetch some objects from 'https://github.com/.../info/lfs'
```

Anyone cloning the repo gets pointer files, and the Next.js build dies with
`Format error decoding Png: Invalid PNG signature`.

### Workaround in the template
The Dockerfile replaces every `.png` that is still an LFS pointer with a
valid 1x1 placeholder PNG before `pnpm turbo run build`. UI images are
placeholders until upstream restores the LFS objects.

## [NOTE] Local builds on arm64 are impractical

The Next.js (Turbopack) build under amd64 emulation hung for 50+ minutes on
Apple Silicon. The same Dockerfile completes in ~2 minutes on a native x86
host. Build and run were verified on x86 (Docker build + `docker run`,
`curl :3000` → HTTP 200).

## Verification (2026-10-20)

- Docker image builds on x86 (Hetzner, native) with the placeholder fix
- Container runs and serves HTTP 200 on port 3000

## Re-test campaign round 2 — 2026-12-21

- **LFS workaround VERIFIED WORKING**: the pre-built image
  `optimum/ai-mcp-app-builder:1.0.0` (public) deploys and serves —
  deployment #1645/1646, external `:3000` → 200. The upstream
  `Shubhamsaboo/awesome-llm-apps` LFS-404 remains, but the template no
  longer builds from that source.
- **NEW [BUG] (fixed here): healthcheck used `localhost`, which resolves to
  `::1` first** (glibc address sorting; `/etc/hosts` lists both) while the
  Next.js app listens on **IPv4 `0.0.0.0:3000` only** — every check failed
  `wget: can't connect ... Connection refused` and the container sat
  `(unhealthy)` despite serving 200 externally. Evidence:
  `/proc/net/tcp` has `00000000:0BB8 ... 0A` (LISTEN), `/proc/net/tcp6`
  has none; `wget http://127.0.0.1:3000/` → OK, `wget http://localhost:3000/`
  → refused. Fix: healthcheck now uses `http://127.0.0.1:3000/` — after
  redeploy (#1646) the container reports `(healthy)`. Lesson: use explicit
  `127.0.0.1` in container healthchecks against IPv4-only listeners.
