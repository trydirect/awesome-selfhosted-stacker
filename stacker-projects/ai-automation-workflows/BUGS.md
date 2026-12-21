# ai-automation-workflows — BUGS

## Fixed — removed from this log per re-test campaign 2026-12-21

- **Server deploy `internal_error` (disk full)** (2026-10-09) — transient
  environment failure (2 GB/38 GB server filled up). Re-tested 2026-12-21 on
  a clean cpx22 campaign server: deployment #1639 completed on the first
  attempt, all six containers up and every exposed service answering 200
  (flowise/n8n/ollama/qdrant). See `EXISTING_DEPLOY_SUCCESS.md`.
