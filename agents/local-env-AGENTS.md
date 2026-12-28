# Local Environment Triggers (On-Demand)

Keep this machine lean: install or activate optional tools only when the active repo or task actually needs them.

- **PHP repo** (`composer.json` or `*.php`): if `php`/`composer` is missing, offer to install via `brew install php composer`. When running PHP static checks, offer `phpstan` if absent.
- **Large codebase** (~30+ source files without `graphify-out/`): offer to run `/graphify .`. Keep the result in that repo's own `graphify-out/` and out of Git.
- **Browser task in Claude Code**: if `agent-browser` CLI is missing, offer to install it before running browser automation.
- **Sensitive repo git safety (Claude Code)**: never silently block `git push`; offer to enable `git-guardrails-claude-code` per project or globally when working on critical repos.
- **Containers, K8s, Rust, and security audits**: run installed deterministic scanners directly when matching files exist (`hadolint` for Dockerfiles, `kubeconform` for K8s manifests, `trivy` for images/repos, `cargo-audit` for Rust, `gitleaks` for secret leaks in git repos). Offer `semgrep` only when deep rule-based SAST is requested and missing.
- **Git commits, pull requests, and tags**: never credit an AI agent or its maker (no `Co-Authored-By`, "Generated with" line, or session link), and never set one as author or committer. When rewriting commits, keep the original author, committer, and timestamps.

## File & Stack Skill Routing (On-Demand)
Load only the matching skill. If it is missing from your skill list, open `~/.gemini/config/skills/<name>/SKILL.md` (Antigravity drops long descriptions when the list is full).
- **Excel, CSV, or any spreadsheet** → `xlsx`. **Word documents** → `docx`.
- **Node.js servers and scripts, including TypeScript** → `node`.

## Security Skill Routing (On-Demand)
Load only the matching skill when reviewing security, vulnerabilities, or threat models:
- **Unfamiliar codebase threat model / trust boundaries** → `audit-context-building`.
- **PR / diff security review & blast radius** → `differential-review`.
- **Footguns, risky APIs, insecure defaults** → `sharp-edges`.
- **Hunting similar bug variants across a repo** → `variant-analysis`.
- **Dependency / lockfile supply-chain risk** → `supply-chain-risk-auditor`.
- **Crypto timing / secret zeroization / Rust unsafe** → `constant-time-analysis`, `zeroize-audit`, `rust-review`.

## Design & UI Skill Routing (On-Demand)
Load only the matching skill when the task involves UI/UX or design (including Indonesian requests like *desain*, *bikin UI*, *tampilan*, *landing page*, *dashboard*, *vibe design*):
- **FigCraft / `.figcraft` / vibe design / wireframes / canvas prototypes** → `figcraft-design` (CLI-first via `figcraft-cli`; use `figcraft` MCP only when already loaded).
- **New UI / visual direction / landing page / redesign** → `frontend-design`.
- **Color palettes, font pairings, design systems, UX/chart/stack guidance** → `ui-ux-pro-max`.
- **Deep design tokens, WCAG AA, motion, or visual-audit standards** → `craft-kit` (only when needed).
