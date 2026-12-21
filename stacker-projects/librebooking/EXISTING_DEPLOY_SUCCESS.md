# librebooking — Existing Server Deploy Success (re-test campaign)

**Date:** 2026-12-21
**Stacker:** 0.3.12 (5fd9094), target: existing server 46.224.34.63 (campaign
test server, cpx22)
**Deployments:** #1635 (image preflight rejected a bad tag), #1637 (DB env
names), **#1638 — verified** (project 869)
**Template:** stacker.yml with re-test fixes applied (see BUGS.md)

## Fixes applied during the re-test (hard bugs)

1. **Nonexistent image tag**: `librebooking/librebooking:7.1.0` does not exist
   (new CLI **image preflight** caught it at step `generate`: "missing,
   inaccessible, or incompatible with required platform linux/amd64").
   → pinned the real release `librebooking/librebooking:8.0.0` (amd64+arm64).
2. **Wrong container port**: template mapped `8080:80`, but the 8.0.0 image
   serves on **8080** inside (Apache; image EXPOSEs 8080). → `8080:8080`.
3. **Wrong DB env names**: template set `DB_HOST/DB_NAME/DB_USER/DB_PASSWORD`;
   the image's entrypoint reads **`LB_DATABASE_HOSTSPEC/LB_DATABASE_NAME/
   LB_DATABASE_USER/LB_DATABASE_PASSWORD`** (verified by grepping
   `/usr/local/bin/entrypoint.sh` in the image). Symptom was
   `DatabaseConnectionException: Connection refused`. → renamed; contract
   fields renamed to match.
4. Added generated **`LB_INSTALL_PASSWORD`** (`install.password`) — gates the
   web installer; required class for the marketplace publish gate.

## Commands

```bash
stacker deploy --target server --server-host 46.224.34.63 --server-user root \
  --server-ssh-key /Users/vasilipascal/work/stacker-project-examples/stacker-project-test
stacker cloud firewall add --public-ports 8080/tcp --server-id 997  # auto-firewall gap (waha BUGS.md)
```

## Verification (deployment #1638)

| Check | Result |
|---|---|
| `stacker status` | ✓ #1638 — completed |
| `docker ps` (server) | `project-app-1 Up`, `project-mysql-1 Up (healthy)` |
| `curl :8080/Web/install` (external) | **200** — `<title>LibreBooking - Installation</title>`, password field present |
| in-network probe `http://app:8080` | 301 → `/Web/` (Apache serving) |
| `curl :8080/Web/` | 500 — expected pre-install state (schema loads via the wizard) |

First-run state: the LibreBooking **installation wizard** at `/Web/install`,
gated by the generated `INSTALL_PASSWORD` (complete setup there — same
first-run class as bunkerweb's `/setup`).
