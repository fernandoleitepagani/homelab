# homelab

Self-hosted home server: Docker Compose services behind Tailscale.

- Plan and rationale: [docs/server-plan.md](docs/server-plan.md)
- Architecture sketch: [docs/images/architecture.png](docs/images/architecture.png)
- Decisions and open items: [docs/decisions.md](docs/decisions.md)
- Roadmap: [docs/roadmap.md](docs/roadmap.md)
- Runbooks (deploy checklist, updates, SSH recovery, rebuild): [docs/runbooks/](docs/runbooks/)

## Layout
| Path | Purpose |
|---|---|
| `host/` | SSH hardening, power settings, Docker daemon config, streaming (Sunshine) |
| `compose/` | Service stacks (network, media, files, ops, ai-memory) |
| `automation/` | Jobs and scripts |

Secrets live in untracked `.env` files; only `.env.example` is committed.
