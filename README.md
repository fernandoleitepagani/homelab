# homelab

Self-hosted home server: Docker Compose services behind Tailscale, restic backups, IaC and a DevOps learning lab.

- Plan and rationale: [docs/server-plan.md](docs/server-plan.md)
- Architecture sketch: [docs/images/architecture.png](docs/images/architecture.png)
- Decisions and open items: [docs/decisions.md](docs/decisions.md)
- Roadmap: [docs/roadmap.md](docs/roadmap.md)

## Layout
| Path | Purpose |
|---|---|
| `host/` | OS, SSH, firewall, Docker, GPU |
| `compose/` | Service stacks (network, media, files, ops, ai-memory) |
| `backup/` | restic (laptop to server), offsite (future) |
| `automation/` | Jobs and scripts |
| `ansible/`, `terraform/` | IaC |
| `k8s/`, `cicd/` | Kubernetes and pipelines |
| `devcontainers/` | Dev environment (dotfiles live in a separate repo) |
| `lab/` | Learning exercises and capstone |
| `future/` | Not now (gaming) |

Secrets live in untracked `.env` files; only `.env.example` is committed.
