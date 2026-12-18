# Hermes Multi-Bot Plan

Multi-agent setup for **Hermes Agent** (`compose/ai-agent`), modeled after Lauren Tan & Peng Zheng's Grok Bot architecture: a **Chief of Staff** coordinator, a **Bot Architect** to audit and refine other bots, and narrow single-job specialist bots with explicit anti-jobs and verification gates.

---

## Current Status (Live)
- **Active profiles (12):** `Chief of Staff` (`default`), `bot-architect`, `personal-assistant`, `engineering-lead`, `code-janitor`, `pr-reviewer`, `idea-scout`, `news-briefing`, `cs-study-manager`, `homelab-sysadmin`, `freelance-scout`, `career-scout` (all running on the multiplexed gateway with `hermes-mobile-app-connector`).
- **Scheduled cron jobs (7):**
  - `morning-briefing` (`30 6 * * *` → `Chief of Staff`)
  - `daily-news-briefing` (`30 6 * * *` → `news-briefing`)
  - `daily-homelab-check` (`0 8 * * *` → `homelab-sysadmin`)
  - `freelance-scout-loop` (`0 10,16 * * 1-5` → `freelance-scout`)
  - `evening-wrapup` (`30 21 * * *` → `Chief of Staff`)
  - `weekly-bot-audit` (`0 20 * * 0` → `bot-architect`)
  - `night-shift-janitor` (`0 2 * * *` → `code-janitor`, **paused** until GitHub is connected)
- **Connected providers:** Anthropic OAuth (Claude Pro/Max subscription, shared across all 12 profiles) + OpenCode Go.
- **Pending connections:** GitHub, Nextcloud (`http://host.docker.internal:8082`), Uptime Kuma (`http://host.docker.internal:3001`), optional web search key.

---

## Architecture Principles
- **One job per bot:** Each bot has a narrow scope, explicit **anti-jobs** (what it must never do), and a **verification gate** before handing off or notifying you.
- **Single entry point:** You talk primarily to the **Chief of Staff** (via Telegram/Discord); it delegates to specialist bots and aggregates updates.
- **Never push to `main`:** Coding bots work on branches and open PRs only after tests/linters pass.
- **Isolated browser:** Bots that need web scraping/interaction (e.g., Freelance Scout, News) use Hermes' isolated `browser_exec` (add `shm_size: 1g` to `compose/ai-agent/compose.yaml` if using local Chromium, or configure `BROWSERBASE_API_KEY`).

---

## 1. Core Backbone (Build First)

### 1. Chief of Staff (Coordinator)
- **Job:** Single entry point via Telegram/Discord. Reads Nextcloud Calendar/Tasks, triages incoming ideas, delegates work to specialist bots, and sends morning + evening briefings.
- **Anti-jobs:** Never writes production code or edits server configs directly; only delegates, tracks, and summarizes.

### 2. Bot Architect ("Dr. Eggbot")
- **Job:** Creates, audits, and refines Hermes skills/subagents. Whenever a bot drifts, hallucinates, or becomes noisy, you report it here and it tightens the prompt, anti-jobs, and verification rules.
- **Anti-jobs:** Never deploys a new scheduled loop without defining its cadence, output format, and failure/anti-job rules.

---

## 2. 24/7 Software Engineering Squad

### 3. Engineering Lead
- **Job:** Watches GitHub repos/issues, breaks features or CS project requirements into small, agent-friendly specs, and dispatches tasks to the worker bots.
- **Verification gate:** Every spec must include concrete acceptance criteria and how to test it.

### 4. Night-Shift Code Janitor / Refactorer
- **Job:** Runs on a schedule while you sleep or are in class—finds dead code, lint issues, missing tests, and dependency updates, and opens clean PRs.
- **Verification gate:** Must run tests and linters and pass before opening a PR.
- **Anti-jobs:** Never pushes directly to `main`; never makes broad unrequested architectural rewrites.

### 5. PR Reviewer & QA Bot
- **Job:** Reviews every PR (yours or another bot's) for bugs, edge cases, security issues, and code style, and checks acceptance criteria before pinging you to merge.
- **Anti-jobs:** Never rubber-stamps without checking diff + test output.

### 6. Idea & Product Scout
- **Job:** Captures raw software ideas you drop into chat, researches existing open-source/competitor solutions, writes a 1-page spec + feasibility check, and queues the best ones in Nextcloud/GitHub.

---

## 3. Daily Life, News, CS, Freelance & Homelab

### 7. Tech & World News Briefing Bot
- **Job:** Runs daily (e.g., 7:00 AM BRT). Summarizes Hacker News, AI/dev releases, Linux/self-hosting news, plus Brazil & general world news—deduplicated, no clickbait, grouped by priority.

### 8. CS Study & Assignment Manager
- **Job:** Tracks university deadlines, exam dates, and syllabi (synced with Nextcloud Tasks/Calendar), breaks large assignments into daily milestones, and generates practice questions/flashcards from lecture notes.

### 9. Homelab Sysadmin
- **Job:** Uses `host.docker.internal` to monitor Uptime Kuma alerts, `/srv` disk usage, Docker container health, and weekly image/security checks—reports issues to Chief of Staff before they become outages.
- **Anti-jobs:** Never runs destructive Docker/disk commands (`down -v`, `rm`, `chown` on `/srv`) without explicit approval.

### 10. Freelance Scout & Profile Optimizer (Upwork & Workana)
- **Job:**
  - **Job scouting:** Periodically scans **Upwork** and **Workana** for postings that match your stack and can be delivered quickly and reliably with your agentic setup (e.g., automation scripts, web apps, APIs, bug fixes, scraping, AI/bot integrations). Filters out low-budget/spam listings, estimates effort vs. payout, and drafts tailored proposals (PT-BR for Workana, EN for Upwork).
  - **Profile optimization:** Periodically audits and revises your Upwork and Workana profiles (headline, bio, portfolio items, skills, rate positioning) based on high-converting listings and completed projects to maximize client replies.
- **Verification gate:** Never submits proposals or edits live profiles automatically—always sends the shortlisted jobs, drafted proposals, and suggested profile edits to you for one-tap approval.

---

## 4. Phase 2 (Later)

### 11. Personal Ops / Errands Bot
- **Job:** Tracks bills, subscriptions, warranties, and price drops (Mercado Livre, Amazon BR, etc.), and drafts routine emails/messages for your approval.

### 12. Career & Internship Scout
- **Job:** Monitors CS internships and remote dev roles matching your stack, tracks applications, and tailors resume/cover-letter drafts.

---

## Suggested Rollout Order
1. **Week 1:** `Chief of Staff` + `Tech & World News Briefing` + `Homelab Sysadmin`
2. **Week 2:** `Night-Shift Code Janitor` + `PR Reviewer` (on one repo first) + `Bot Architect`
3. **Week 3:** `Freelance Scout & Profile Optimizer` (enable `browser_exec` / `shm_size: 1g`) + `CS Study & Assignment Manager`
4. **Week 4+:** `Engineering Lead`, `Idea & Product Scout`, and Phase 2 bots
