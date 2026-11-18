# homelab

Self-hosted home server: Docker Compose services behind Tailscale.

- Plan and rationale: [docs/server-plan.md](docs/server-plan.md)
- Architecture sketch: [docs/images/architecture.png](docs/images/architecture.png)
- Decisions and open items: [docs/decisions.md](docs/decisions.md)
- Roadmap: [docs/roadmap.md](docs/roadmap.md)
- Runbooks (deploy checklist and log, updates, SSH recovery, rebuild): [docs/runbooks/](docs/runbooks/)
- Dev containers plan: [docs/devcontainers-plan.md](docs/devcontainers-plan.md)

## Layout
| Path | Purpose |
|---|---|
| `host/` | SSH hardening, power settings, Docker daemon config |
| `compose/` | Service stacks (network, media, files, ops, ai-memory) |
| `automation/` | Jobs and scripts |
| `devcontainers/` | Dev environment (dotfiles live in a separate repo) |
| `future/` | Not now (gaming) |

Secrets live in untracked `.env` files; only `.env.example` is committed.
