# homelab

Self-hosted home server: Docker Compose services behind Tailscale, and Ansible.

- Plan and rationale: [docs/server-plan.md](docs/server-plan.md)
- Architecture sketch: [docs/images/architecture.png](docs/images/architecture.png)
- Decisions and open items: [docs/decisions.md](docs/decisions.md)
- Roadmap: [docs/roadmap.md](docs/roadmap.md)

## Layout
| Path | Purpose |
|---|---|
| `host/` | OS, SSH, firewall, Docker, GPU |
| `compose/` | Service stacks (network, media, files, ops, ai-memory) |
| `automation/` | Jobs and scripts |
| `ansible/` | Rebuild the server idempotently (stub) |
| `devcontainers/` | Dev environment (dotfiles live in a separate repo) |
| `future/` | Not now (gaming) |

Secrets live in untracked `.env` files; only `.env.example` is committed.
