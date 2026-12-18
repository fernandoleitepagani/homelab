# Plan: Recreating the 15-Bot Setup on OpenBot (`openbot-hub/openbot`)

End-to-end plan to deploy **OpenBot** (`openbot.run`) on `omarchy-tower` following existing homelab Docker conventions, connect both your **Claude** and **Gemini** subscriptions ($0 API spend), migrate all **15 specialist bots** + scheduled workflows, and use them live on your **desktop and mobile apps**.

---

## Phase 1 — Homelab Stack Setup (`compose/openbot/`)
Follow the exact same pattern as `compose/ai-agent/` and the other stacks:

1. **Create stack directory & persistent data folder:**
   - Repo folder: `compose/openbot/`
   - Host data folder: `/srv/data/openbot` (bind-mounted to `/data` in the container — stores DB, workspaces, logs, credentials, and keyring).
2. **Fetch official security profile:**
   - Download `seccomp.json` from `https://raw.githubusercontent.com/openbot-hub/openbot/main/docker/seccomp.json` into `compose/openbot/seccomp.json` (required for OpenBot's internal Electron/Chromium sandbox without running privileged).
3. **Write `compose/openbot/compose.yaml`:**
   ```yaml
   # OpenBot stack: openbot-hub/openbot (multi-agent workspace + desktop/mobile sync).
   services:
     openbot:
       container_name: openbot
       image: ghcr.io/openbot-hub/openbot:latest
       environment:
         - TZ=${TZ}
       env_file:
         - .env
       security_opt:
         - seccomp=./seccomp.json
         - no-new-privileges:true
       shm_size: 1g
       stop_grace_period: 60s
       volumes:
         - /srv/data/openbot:/data
       extra_hosts:
         - "host.docker.internal:host-gateway" # Reach Nextcloud, Uptime Kuma, Arr, etc.
       restart: unless-stopped
   ```
   *(No inbound ports needed — OpenBot pairs to desktop/mobile apps over encrypted outbound WebRTC/relay tunnels.)*
4. **Add `.env.example` & untracked `.env`:**
   - `TZ=America/Sao_Paulo`
5. **Integrate with homelab tooling:**
   - Add `compose/openbot` to `STACKS` in `Makefile`.
   - Add an entry under `- AI:` in `compose/ops/homepage/services.yaml` pointing to `https://openbot.run/app`.
   - Validate with `docker compose config -q`.

---

## Phase 2 — Bring Container Live & Pair Desktop + Mobile Apps
1. **Start the container:**
   ```bash
   cd ~/homelab/compose/openbot && docker compose up -d
   ```
2. **Authenticate the server instance:**
   ```bash
   docker exec -it openbot openbot login
   ```
   - Enter your email and one-time verification code.
   - Verify container logs show the instance online and connected to the relay.
3. **Connect your client apps:**
   - **Desktop:** Install/open the OpenBot desktop app (or `https://openbot.run/app`) and sign in with the same account. Confirm `omarchy-tower` appears as your online host.
   - **Mobile:** Install the OpenBot mobile app (iOS/Android), sign in with the same account, and confirm you can message the host from your phone (test over Tailscale and mobile data).

---

## Phase 3 — Connect Claude & Gemini Subscriptions ($0 API Spend)
OpenBot supports native subscription/OAuth logins (via Claude Code & Gemini CLI/OAuth) so your existing plans drive the bots with zero API billing:

1. **Connect Claude Pro/Max subscription:**
   - Authenticate Claude OAuth inside OpenBot (via OpenBot Settings → Providers → Claude, or CLI login inside the container).
   - Verify a test prompt responds using your Claude plan.
2. **Connect Google / Gemini subscription:**
   - Authenticate Google/Gemini OAuth inside OpenBot (Settings → Providers → Gemini).
   - Verify a test prompt responds using your Gemini plan.
3. **Assign models by role (optimize plan limits):**
   - **Claude Sonnet** for heavy reasoning/coding/architecture: `Chief of Staff`, `bot-architect`, `engineering-lead`, `code-janitor`, `pr-reviewer`, `design-lead`, `product-manager`.
   - **Gemini Hydrogen / Helium** for high-context/research/scouting/briefings (spreads load across both plans): `news-briefing`, `idea-scout`, `freelance-scout`, `career-scout`, `context-listener`, `cs-study-manager`, `personal-assistant`, `homelab-sysadmin`.

---

## Phase 4 — Recreate All 15 Bots (Porting `SOUL.md`s)
Create each bot as a persistent teammate in OpenBot, porting the exact **Core Job**, **Explicit Anti-Jobs**, **Output Format**, and **Verification Gate** from `/srv/data/hermes/profiles/*/SOUL.md`:

| Group | Bots | Primary Model |
| :--- | :--- | :--- |
| **Core Backbone** | `Chief of Staff`, `bot-architect` (Dr. Eggbot) | Claude |
| **Product & Engineering Squad** | `product-manager`, `design-lead`, `engineering-lead`, `code-janitor`, `pr-reviewer`, `idea-scout` | Claude (`idea-scout` → Gemini) |
| **Life, Study, Ops & Income** | `personal-assistant`, `context-listener`, `news-briefing`, `cs-study-manager`, `homelab-sysadmin`, `freelance-scout`, `career-scout` | Gemini |

---

## Phase 5 — Channels, Schedules & Local Homelab Script
1. **Create Shared Channels (Multiplayer Collaboration):**
   - **`#hq`** — `Chief of Staff`, `personal-assistant`, `context-listener`, `bot-architect` (daily briefings, triage, audits).
   - **`#engineering`** — `product-manager`, `design-lead`, `engineering-lead`, `code-janitor`, `pr-reviewer`, `idea-scout` (specs → UI → code → review).
   - **`#ops-and-income`** — `homelab-sysadmin`, `freelance-scout`, `career-scout`, `news-briefing`, `cs-study-manager`.
2. **Port the Homelab Health Script:**
   - Copy `/srv/data/hermes/scripts/check-homelab.sh` into `/srv/data/openbot/scripts/check-homelab.sh` so `homelab-sysadmin` can check all 13 services + `/srv` disk usage via `host.docker.internal`.
3. **Configure Scheduled Routines (`America/Sao_Paulo`):**
   - `06:30` daily — `Chief of Staff` (morning briefing) + `news-briefing` (daily news)
   - `08:00` daily — `homelab-sysadmin` (run `check-homelab.sh`)
   - `10:00` & `16:00` Mon–Fri — `freelance-scout` (Upwork & Workana)
   - `21:30` daily — `Chief of Staff` (evening wrap-up)
   - `20:00` Sundays — `bot-architect` (weekly fleet & quota audit)
   - `02:00` daily — `code-janitor` *(kept paused until GitHub is connected)*

---

## Phase 6 — Final Verification Checklist
- [ ] `openbot` container healthy and auto-restarting (`docker ps`)
- [ ] Desktop app and mobile app both paired to `omarchy-tower`
- [ ] Claude Pro/Max and Gemini subscriptions both authenticated and responding ($0 API spend)
- [ ] All 15 bots live with strict Poteto-Mode instructions and anti-jobs
- [ ] Shared channels (`#hq`, `#engineering`, `#ops-and-income`) tested with an `@mention` handoff
- [ ] `homelab-sysadmin` runs `check-homelab.sh` cleanly from inside `openbot`
- [ ] All 6 active schedules + 1 paused janitor schedule configured
- [ ] `compose/openbot/`, `Makefile`, and `Homepage` committed and pushed to `origin/main`
