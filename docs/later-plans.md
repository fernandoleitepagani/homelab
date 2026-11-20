# Later plans: AI memory, cloud gaming

None of these is deployed. Each section says what it is, how it would fit this server, what to decide first and the risks. Facts about third-party projects come from their own pages and general knowledge; verify versions, image names and variables before writing compose files, as in `compose/README.md`.

## 1. AI memory server (stack: `compose/ai-memory`)
**What:** [akitaonrails/ai-memory](https://github.com/akitaonrails/ai-memory) (MIT). Long-term memory for AI coding agents: one Rust binary runs an MCP/HTTP server that owns a data directory (git-versioned markdown wiki as source of truth, raw transcripts, SQLite with full-text search and optional embeddings). Agents (Claude Code and many others) connect over MCP or the HTTP API and use hooks to capture sessions and fetch a brief at session start. This replaces the earlier "needs a spec" item.

**Install method:** Docker image `akitaonrails/ai-memory` (amd64/arm64). Its quick start runs one container with port **49374** bound to `127.0.0.1` and a volume at `/data`. No external database; no GPU requirement stated. Embedding models are optional (hosted providers or local models); search works without API keys.

**Fit and constraints**
- Single small service: `ports: 49374:49374`, volume `/srv/data/ai-memory:/data`.
- **Authentication:** the page says the Docker quick start has **no authentication** and the server binds to loopback by default; native installs get a bearer token. Exposing it on the server's network (Tailscale or LAN) means it must have a token (or user accounts/OIDC) configured. Find the exact setting in the project's docs before writing the file; do not publish the port without auth.
- Clients: Claude Code on the laptop connects over Tailscale (`http://omarchy-tower:49374`) through MCP registration and `install-hooks` (per the project's docs). Use the same server from every machine so context follows you.
- It stores session transcripts: treat the data directory as sensitive, keep it out of the repo, and include it in backups (the wiki is a git repo, SQLite is a single file).
- Maintenance: active repository (frequent commits, changelog, upgrade guides for 2.x to 3.0). Pin the image tag instead of `latest` here, since major upgrades have migration steps.

**Decide first:** which agents will use it; whether embeddings (and which provider, cost) or keyword search only; token vs per-user accounts.

**Steps when ready:** read the project's Docker and auth docs; write `compose/ai-memory/{compose.yaml,.env.example,README.md}` (token in `.env`); `mkdir /srv/data/ai-memory`; start; register the MCP server and hooks on the laptop; test a handoff; add to Homepage, Uptime Kuma and backups.

## 2. Cloud gaming
Moved to `host/streaming/README.md` (setup steps and checklist).

## Order suggested
1. Backups (not in this document, but more important than all three).
2. AI memory (small, immediately useful for your workflow).
3. Cloud gaming last, after testing the network.
